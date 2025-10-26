class CreateUsers < ActiveRecord::Migration[8.1]
  def change
    create_table :users do |t|
      t.string :name
      t.string :email
      t.string :password_digest
      t.boolean :admin
      t.boolean :activated
      t.datetime :activated_at

      t.timestamps
    end
    add_index :users, :email, unique: true
  end
end
