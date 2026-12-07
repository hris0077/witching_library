module Graph
  class HumanReview < Node
    def updates(state, resume)
      raise Graph::Interrupt.new(payload: state.summary) if resume.nil?
      {
        human_decision: resume[:decision],
        human_feedback: resume[:reason]
      }
    end
  end
end
