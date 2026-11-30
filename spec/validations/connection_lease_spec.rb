RSpec.describe 'the connection a save uses' do
  # Since Rails 7.2, `Model.connection` leases the calling thread a connection until the thread ends or its executor
  # completes. A thread with no executor of its own (a heartbeat beside a job, a worker thread) kept one for as long
  # as it lived after its first save, and `with_connection` around the save could not give it back.
  let(:pool) { ActiveRecord::Base.connection_pool }

  before { define_database(postgresql_configuration) }

  context 'with validates_db_uniqueness_of' do
    before do
      define_table do |t|
        t.string :field
        t.index :field, unique: true
      end
    end

    let(:klass) { define_class { validates_db_uniqueness_of :field } }

    %i[save save!].each do |method|
      it "leaves a thread that runs #{method} holding no connection" do
        saved, leased = Thread.new do
          pool.with_connection { klass.new(field: "#{method}-1").public_send(method) }
          [klass.exists?(field: "#{method}-1"), pool.active_connection?]
        end.value

        expect(saved).to be(true)
        expect(leased).to be_falsey
      end
    end

    it 'still turns a collision into a validation error in a thread' do
      klass.create!(field: 'taken')

      errors, leased = Thread.new do
        record = klass.new(field: 'taken')
        pool.with_connection { record.save }
        [record.errors.messages, pool.active_connection?]
      end.value

      expect(errors).to eq(field: ['has already been taken'])
      expect(leased).to be_falsey
    end

    # A save holds its connection through `with_connection`, which does not count as a permanent lease, so asking
    # the model for `connection` inside it raised with `:disallowed` and warned with `:deprecated`.
    it 'saves with permanent connection checkouts disallowed' do
      previous = ActiveRecord.permanent_connection_checkout
      ActiveRecord.permanent_connection_checkout = :disallowed
      pool.release_connection

      expect(pool.with_connection { klass.new(field: 'checked-out').save! }).to be(true)
    ensure
      ActiveRecord.permanent_connection_checkout = previous
    end
  end

  context 'with db_belongs_to' do
    before do
      stub_const('LeaseParent', Class.new(ActiveRecord::Base) { self.table_name = 'lease_parents' })

      ActiveRecord::Schema.define(version: 1) do
        create_table :lease_parents
        create_table :lease_members do |t|
          t.belongs_to :lease_parent, foreign_key: true
        end
      end
    end

    # The foreign key lookup (`Adapters::BaseAdapter#foreign_keys`) runs when the class is first used, here in the
    # thread.
    it 'turns a missing parent into a validation error in a thread, holding no connection after' do
      errors, leased = Thread.new do
        klass = define_class(ActiveRecord::Base, :lease_members) { db_belongs_to :lease_parent }
        record = klass.new(lease_parent_id: -1)
        pool.with_connection { record.save }
        [record.errors.details, pool.active_connection?]
      end.value

      expect(errors).to eq(lease_parent: [{ error: :blank }])
      expect(leased).to be_falsey
    end
  end
end
