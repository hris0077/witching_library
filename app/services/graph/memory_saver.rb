module Graph
  class MemorySaver
    attr_reader :store

    def initialize
      @store = Hash.new { |h, k| h[k] = [] }
    end

    def save(thread_id, label:, state:)
      @store[thread_id] << { label: label, state: state }
    end

    def load(thread_id)
      @store[thread_id]
    end
  end
end
