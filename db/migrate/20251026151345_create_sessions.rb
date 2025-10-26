class CreateSessions < ActiveRecord::Migration[8.1]
  def change
    create_table :sessions do |t|
      t.references :user, null: false, foreign_key: true
      t.string :token
      t.datetime :expires_at
      t.string :ip_address
      t.text :user_agent

      t.timestamps
    end
    add_index :sessions, :token, unique: true
  end
end
