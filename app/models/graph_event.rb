# == Schema Information
#
# Table name: graph_events
#
#  id         :bigint           not null, primary key
#  data       :jsonb
#  name       :string
#  node       :string
#  step       :integer
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  thread_id  :string
#
# Indexes
#
#  index_graph_events_on_thread_id_and_step  (thread_id,step) UNIQUE
#
class GraphEvent < ApplicationRecord
  NAMES = %w[node_started node_finished routed paused resumed finished exhausted error].freeze

  validates :thread_id, :step, presence: true
  validates :name, inclusion: { in: NAMES }

  def self.next_step(thread_id)
    where(thread_id: thread_id).maximum(:step).to_i + 1
  end
end
