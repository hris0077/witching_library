class CreateGraphCheckpoints < ActiveRecord::Migration[8.1]
  def change
    create_table :graph_checkpoints do |t|
      t.string   :thread_id, null: false
      t.string   :node,      null: false
      t.jsonb    :state,     null: false, default: {}
      t.timestamps
    end
  end
end
