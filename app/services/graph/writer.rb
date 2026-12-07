module Graph
  class Writer < Node
    def updates(state, resume)
      summary = "Resume of listed books and mood"
      summary += " (revised: #{state.human_feedback})" if state.human_feedback.present?
      { summary: summary }
    end
  end
end
