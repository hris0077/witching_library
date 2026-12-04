module Graph
  class CompiledGraph
    MAX_ATTEMPTS = 3
    attr_reader :nodes, :routers, :allowed, :checkpointer

    def initialize(nodes:, routers:, allowed:, checkpointer: nil, answer: nil)
      @nodes, @routers, @allowed, @checkpointer, @answer = nodes, routers, allowed, checkpointer, answer
    end

    def run(initial_state, thread_id:, answer: nil)
      attempts = Hash.new(0)

      if answer.nil?
        current = Workflow::START
        state = initial_state
        Rails.event.notify("graph.node_started", thread_id: thread_id)
      else
        snapshot = @checkpointer.load(thread_id).last
        current = snapshot[:label]
        state = snapshot[:state]
        Rails.event.notify("graph.resumed", thread_id: thread_id, from: current)
      end

      loop do
        from = current
        current = @routers[current].call(state)
        Rails.event.notify("graph.routed", thread_id: thread_id, from: from, to: current)
        break if current == Workflow::FINISH || attempts[current] >= MAX_ATTEMPTS
        raise Graph::UnknownNode, "No node called #{current.inspect}" unless @nodes.key?(current)
        begin
          started = Time.now
          state = @nodes[current].call(state, answer)
        rescue Graph::Interrupt => e
          Rails.event.notify("graph.paused", thread_id: thread_id, node: current, summary: e.payload)
          return Result.paused(payload: e.payload, thread_id: thread_id)
        end

        ms = ((Time.now - started) * 1000).round
        Rails.event.notify("graph.node_finished", thread_id: thread_id, node: current, duration_ms: ms)

        answer = nil
        @checkpointer.save(thread_id, label: current, state: state)
        attempts[current] += 1
      end

      name = current == Workflow::FINISH ? "graph.finished" : "graph.exhausted"
      Rails.event.notify(name, thread_id: thread_id)
      Result.finished(state: state)
    end
  end
end
