Spinoff.migration(2) do |schema|
  schema.add_column(:pages, :views, :integer, null: false, default: 0)
  schema[:pages].insert(title: "seed")
end
