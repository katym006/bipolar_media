class AddPolarPageFields < ActiveRecord::Migration[8.1]
  def change
    add_column :articles, :cover, :string
    add_column :articles, :submission_status, :string, default: "draft", null: false
    add_column :mood_entries, :anxiety_level, :integer
    add_column :screening_tests, :category, :string
    add_column :screening_tests, :short_name, :string
    add_column :screening_tests, :answer_options, :json
    create_table :pending_registrations do |t|
      t.string :email, null: false
      t.string :encrypted_password, null: false
      t.string :code_digest, null: false
      t.datetime :expires_at, null: false
      t.integer :attempts, default: 0, null: false
      t.timestamps
    end
    add_index :pending_registrations, :expires_at
  end
end
