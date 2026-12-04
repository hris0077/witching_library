class GraphCheckpoint < ApplicationRecord
  validates :thread_id, presence: true
end
