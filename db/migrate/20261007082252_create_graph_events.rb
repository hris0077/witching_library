class CreateGraphEvents < ActiveRecord::Migration[8.1]
  def change
    create_table :graph_events do |t|
      t.string :thread_id
      t.integer :step
      t.string :name
      t.string :node
      t.jsonb :data
      t.timestamps
    end

    add_index :graph_events, [ :thread_id, :step ], unique: true
  end
end
