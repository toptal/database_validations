# Changelog

## Unreleased - xxxx-xx-xx

## [2.1.4] - 2026-11-30
- Fix a save leasing its thread a connection until the thread ends. `save`/`save!`, the unique index lookup and the foreign key lookup asked the model for `connection`, which since Rails 7.2 leases one to the calling thread; a thread with no executor of its own (a worker or heartbeat thread) kept it for as long as it lived, and `with_connection` around the save could not give it back. They now borrow it (`Model.transaction`, `Model.with_connection`)
- Fix a save raising with `ActiveRecord.permanent_connection_checkout = :disallowed`, and warning with `:deprecated`. The same calls asked for `connection` inside the save's own `with_connection`, which is not a permanent lease

## [2.1.3] - 2026-11-09
- Fix `db_belongs_to` raising `ActiveRecord::InvalidForeignKey` on PostgreSQL when the table the key is on has row-level security. PostgreSQL omits the `Key (...)=(...)` values from the violation there, `Key is not present in table "companies"`, so the columns are now read from the constraint the message names
- Fix `db_belongs_to` reporting a composite key's tenant association instead of the parent's. When every column's row exists, the key refuses the combination (a parent of another tenant); the error went to the first matching association, the tenant's in a key that leads with it, and now goes to the last, the parent's
- Fix `db_belongs_to` reporting a foreign key violated by another table as the record's own. A child saved inside the record's save (a callback, an autosaved association) whose key shares a column with one of the record's `db_belongs_to` associations, such as a composite key's tenant column, had its failure added as that association's `must exist` error, so `save` returned `false` instead of raising. The violation is now handled only when its table is the record's: PostgreSQL and MySQL name it in the message, SQLite in the failed statement; when it cannot be read, as before

## [2.1.2] - 2026-10-27
- Fix `db_belongs_to` raising `ActiveRecord::InvalidForeignKey` for a violated composite foreign key on PostgreSQL. Its error names every column of the key, `Key (tenant_id, company_id)`; each is now a candidate, so the association's `must exist` error is added instead
- Fix `validates_db_uniqueness_of` raising `NoMethodError` on PostgreSQL when the table has row-level security. PostgreSQL omits the `Key (...)=(...)` detail from the unique violation there, so the error is now matched by its index name only

## [2.1.1] - 2026-03-31
- `lint_roller` is removed as dependency. It is not needed

## [2.1.0] - 2026-03-31
- Add RuboCop plugin system via LintRoller for RuboCop >= 1.72

## [2.0.0] - 2026-03-20
### Improvements

- Add Rails 8.1 support
- Set minimum Ruby version to 3.2 and minimum Rails version to 7.2
- Remove Rails 5 compatibility code
- Loosen gemspec development dependency version constraints
- Modernize CI configuration and add dedicated RuboCop workflow
- Consolidate database configuration into `config/database.yml`
- Add local development database setup with Docker Compose
- Fix RuboCop integration. Thank to [Evgeny Matveyev](https://github.com/evgeny-matveev) for fixing it.
- Add SQLite support for `db_belongs_to` validation
- Add SQLite support for `validates_db_uniqueness_of` options: `index_name`, `where`, and complex indexes

## [1.1.1] - 14-03-2022
### Improvements

- Skip checking of foreign keys and unique indexes presence for abstract classes.

## [1.1.0] - 19-11-2021
### Improvements

- Add `rescue: :default|:always` option to `DbUniquenessValidator`.

## [1.0.1]
### Fixes

- Add support of Ruby 3. Thanks [John Duff](https://github.com/jduff) for the contribution.

## [1.0.0]
### Fixes

- Remove deprecation warning when `connection_config` is used in Rails 6.1 (Use connection_db_config instead). Thanks [Alfonso Uceda](https://github.com/AlfonsoUceda) for the contribution.

## [0.9.4] - 30-09-20
### Fixes

- Respect `validate: false` option when using `save/save!` for Rails 5+. Thanks [Arkadiy Zabazhanov](https://github.com/pyromaniac) for the contribution.

## [0.9.3] - 24-09-20
### Improvements

- Add support of different `mode` to `DbUniquenessValidator`. Thanks [Arkadiy Zabazhanov](https://github.com/pyromaniac) for the contribution.

## [0.9.2] - 16-09-20
### Improvements

- Fix a warning message from newest Ruby version

## [0.9.1] - 24-06-20
### Improvements

- Fix support of newest MySQL version
- Add case sensitive option to `validate_db_uniqueness_of` RSpec matcher

## [0.9.0] - 28-07-19
### Improvements

- Change the way of storing database validations
- Improve performance
- Refactor
- New syntax sugar

## [0.8.10] - 21-02-19
### Improvements
- Internal improvements
- We raise an error if `scope` or `where` options are missed for the `validates_db_uniqueness_of`

## [0.8.9] - 13-02-19
### Bugs
- Hot-fix for `validate_db_uniqueness_of` RSpec matcher

## (removed) [0.8.8] - 13-02-19
### Bugs
- Hot-fix for `validates_db_uniqueness_of`

## (removed) [0.8.7] - 13-02-19
### Improvements
- Refactor and performance improvement

## [0.8.6] - 11-02-19
### Improvements
- Refactor and slight performance improvement

## [0.8.5] - 05-02-19
### Bugs
- Fix a behavior for 3rd parties such as `simple_form`

## [0.8.4] - 06-02-19
### Bugs
- Fix a bug for `db_belongs_to`, validation should check `blank?` not `nil?`

## [0.8.3] - 05-02-19
### Bugs
- Fix bug for `db_belongs_to` when we skip other validations if the relation is missing

## [0.8.2] - 10-01-18
### Bugs
- Fix RuboCop cop for `validates_db_uniqueness_of` to catch `validates_uniqueness_of` definition too.

## [0.8.1] - 09-01-18
### Features
- Add RuboCop cop for `db_belongs_to` and `validates_db_uniqueness_of`

## [0.8.0] - 30-11-18
### Features
- Add `db_belongs_to`

## [0.7.3] - 2018-10-18
### Features
- Add support of `case_sensitive` option for `valid?` for `PostgreSQL`

## [0.7.2] - 2018-10-17
### Features
- Extend RSpec matcher to accept instance of model

## [0.7.1] - 2018-10-17
### Bugs
- Fix rake task issue for rails
- Adjust RSpec matcher to support `index_name` option

## [0.7.0] - 2018-10-16
### Features
- Add support of `index_name` option to `PostgreSQL` and `MySQL` databases
