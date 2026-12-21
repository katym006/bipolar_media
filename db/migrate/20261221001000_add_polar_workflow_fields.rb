class AddPolarWorkflowFields < ActiveRecord::Migration[8.1]
  def change
    add_column :mood_entries, :scale_max, :integer, default: 10, null: false
    add_column :mood_entries, :share_requested, :boolean, default: false, null: false
    add_column :screening_tests, :publication_status, :string, default: "published", null: false
  end
end
