# Stops officials pointing at users that no longer exist. Deleting a user who
# still has officials fails instead of removing their certifications: merge
# moves them to the other account, and account deletion removes them first.
#
# Reassign or remove the officials without a user before running this. They may
# be real certifications, so this doesn't remove them.
#
# Production's tables predate schema.rb and differ from it: officials is MyISAM,
# which ignores foreign keys, and its user_id is signed while users.id is
# unsigned. Both need to match before InnoDB can enforce the constraint. This can
# be run again if it stops partway, as MariaDB can't roll back schema changes.
class AddOfficialsUserForeignKey < ActiveRecord::Migration[7.2]
  def up
    orphans = select_values(<<~SQL)
      SELECT officials.id FROM officials
      LEFT JOIN users ON users.id = officials.user_id
      WHERE users.id IS NULL
    SQL
    raise "Officials without a user, reassign or remove them first: #{orphans.join(', ')}" if orphans.any?

    execute 'ALTER TABLE officials ENGINE=InnoDB'
    # Signed in databases created from schema.rb, unsigned in production
    user_id_type = columns(:users).find { |column| column.name == 'id' }.sql_type
    execute "ALTER TABLE officials MODIFY user_id #{user_id_type} NOT NULL"
    add_foreign_key :officials, :users, name: 'officials_ibfk_1'
  end

  # Leaves officials on InnoDB, with user_id matching users.id
  def down
    remove_foreign_key :officials, name: 'officials_ibfk_1'
  end
end
