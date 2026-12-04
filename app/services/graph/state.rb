module Graph
  class State
    attr_reader :documents, :evaluation, :total_rounds, :resume, :summary, :human_decision, :human_feedback

    def initialize(
        documents: [],
        total_rounds: 0,
        evaluation: nil,
        summary: nil,
        human_decision: nil,
        human_feedback: nil
      )
      @documents = documents.dup.freeze
      @total_rounds = total_rounds.dup.freeze
      @evaluation = evaluation.dup.freeze
      @total_rounds = total_rounds.dup.freeze
      @summary = summary.dup.freeze
      @human_decision = human_decision.dup.freeze
      @human_feedback =  human_feedback.dup.freeze
    end

    def with(
      documents: @documents,
      evaluation: @evaluation,
      total_rounds: @total_rounds,
      human_decision: @human_decision,
      human_feedback: @human_feedback,
      summary: @summary
    )
      self.class.new(
        documents: documents,
        evaluation: evaluation,
        total_rounds: total_rounds,
        summary: summary,
        human_decision: human_decision,
        human_feedback: human_feedback
      )
    end

    def to_h
      { documents:, evaluation:, total_rounds:, summary:, human_decision:, human_feedback: }
    end

    def self.from_h(hash)
      attrs = hash.symbolize_keys
      attrs[:human_decision] = attrs[:human_decision]&.to_sym
      new(**attrs)
    end
  end
end
