module Graph
  module Result
    def self.paused(payload:, thread_id:)
      Paused.new(payload: payload, thread_id: thread_id)
    end

    def self.finished(state:)
      Finished.new(state: state)
    end

    class Paused
      attr_reader :payload, :thread_id

      def initialize(payload:, thread_id:)
        @payload, @thread_id = payload, thread_id
      end
    end

    class Finished
      attr_reader :state

      def initialize(state:)
        @state = state
      end
    end
  end
end
