module Graph
  class Writer < Node
    def call(state, resume = nil)
      # values = { summary: "Resume of listed books and mood", total_rounds: state.total_rounds + 1 }
      # state.with(**values)

      puts "this is the #{@name} node"
      summary = "Resume of listed books and mood"
      summary += " (revised: #{state.human_feedback})" if state.human_feedback.present?
      state.with(summary: summary, total_rounds: state.total_rounds + 1)
    end
  end
end
