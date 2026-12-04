module Graph
  class HumanReview < Node
    def call(state, resume = nil)
      raise Graph::Interrupt.new(payload: state.summary) if resume.nil?
      puts "this is the #{@name} node"
      state.with(
        human_decision: resume[:decision],
        human_feedback: resume[:reason],
        total_rounds: state.total_rounds + 1
      )
    end
  end
end
