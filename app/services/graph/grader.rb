module Graph
  class Grader < Node
    # def call(state, resume = nil)
    #   puts "this is the grader node"
    #   state.with(evaluation: 6, total_rounds: state.total_rounds + 1)
    # end

    def updates(state, resume)
      { evaluation: 6 }
    end
  end
end
