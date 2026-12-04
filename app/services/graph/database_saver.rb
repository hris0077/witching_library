module Graph
  class DatabaseSaver
    attr_reader :model

    def initialize(model: GraphCheckpoint)
      @model = model
    end

    def save(thread_id, label:, state:)
      @model.create!(thread_id: thread_id, node: label, state: state.to_h)
    end

    def load(thread_id)
      @model.where(thread_id: thread_id).order(:id).map do |row|
        { label: row.node.to_sym, state: Graph::State.from_h(row.state) }
      end
    end
  end
end
