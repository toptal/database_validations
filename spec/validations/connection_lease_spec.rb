RSpec.describe 'the connection a save uses' do
  # Since Rails 7.2, `Model.connection` leases the calling thread a connection until the thread ends or its executor
  # completes. A thread with no executor of its own (a heartbeat beside a job, a worker thread) kept one for as long
  # as it lived after its first save, and `with_connection` around the save could not give it back.
  before do
    define_database(postgresql_configuration)

    define_table do |t|
      t.string :field
      t.index :field, unique: true
    end
  end

  let(:klass) { define_class { validates_db_uniqueness_of :field } }

  %i[save save!].each do |method|
    it "leaves a thread that runs #{method} holding no connection" do
      pool = ActiveRecord::Base.connection_pool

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
      ActiveRecord::Base.connection_pool.with_connection { record.save }
      [record.errors.messages, ActiveRecord::Base.connection_pool.active_connection?]
    end.value

    expect(errors).to eq(field: ['has already been taken'])
    expect(leased).to be_falsey
  end
end
