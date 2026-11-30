# Stops officials pointing at users that no longer exist. Deleting a user who
# still has officials fails instead of removing their certifications: merge
# moves them to the other account, and account deletion removes them first.
#
# Reassign or remove the officials without a user before running this. They may
# be real certifications, so this doesn't remove them.
class AddOfficialsUserForeignKey < ActiveRecord::Migration[7.2]
  def up
    orphans = select_values(<<~SQL)
      SELECT officials.id FROM officials
      LEFT JOIN users ON users.id = officials.user_id
      WHERE users.id IS NULL
    SQL
    raise "Officials without a user, reassign or remove them first: #{orphans.join(', ')}" if orphans.any?

    add_foreign_key :officials, :users, name: 'officials_ibfk_1'
  end

  def down
    remove_foreign_key :officials, name: 'officials_ibfk_1'
  end
end
