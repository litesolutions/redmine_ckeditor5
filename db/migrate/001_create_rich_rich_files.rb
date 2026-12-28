# The migrations shipped by the rich gem cannot run on current Rails versions,
# so the table it needs is created here with the same final structure.
class CreateRichRichFiles < ActiveRecord::Migration[6.1]
  def up
    # Already created by the legacy redmine_ckeditor (CKEditor 4) plugin.
    return if table_exists?(:rich_rich_files)

    create_table :rich_rich_files do |t|
      t.timestamps
      t.string :rich_file_file_name
      t.string :rich_file_content_type
      t.integer :rich_file_file_size
      t.datetime :rich_file_updated_at
      t.string :owner_type
      t.integer :owner_id
      t.text :uri_cache
      t.string :simplified_type, :default => "file"
    end
  end

  def down
    # The table is kept: it lists the images used in existing contents and may
    # belong to the legacy plugin.
  end
end
