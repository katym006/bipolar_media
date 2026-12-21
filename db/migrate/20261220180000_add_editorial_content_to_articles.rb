class AddEditorialContentToArticles < ActiveRecord::Migration[8.1]
  def change
    add_column :articles, :slug, :string
    add_index :articles, :slug, unique: true
    add_column :articles, :editorial_metadata, :json, default: {}, null: false
    add_column :test_questions, :answer_options, :json
  end
end
