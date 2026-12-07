require "rails_helper"

RSpec.describe Graph::HumanReview do
  it "pauses the graph flow when there is no answer yet" do
    human_review = described_class.new(name: :human_review)

    expect { human_review.call(Graph::State.new, nil) }.to raise_error(Graph::Interrupt)
  end

  it "saves the person's decision and feedback" do
    human_review = described_class.new(name: :human_review)
    result = human_review.call(Graph::State.new, { decision: "reject",  reason: "too short" })
    expect(result).to have_attributes({ documents: [], human_decision: "reject", human_feedback: "too short", total_rounds: 1 })
  end
end
