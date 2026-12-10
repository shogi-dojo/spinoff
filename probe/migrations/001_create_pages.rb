Spinoff.migration(1) do |schema|
  schema.create_table(:pages) do |t|
    t.primary_key :id
    t.string :title, null: false
  end
end
