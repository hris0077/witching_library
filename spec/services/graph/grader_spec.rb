require "rails_helper"

RSpec.describe Graph::Grader do
  it "adds evaluation to the state" do
    grader = described_class.new(name: :grader)
    result = grader.call(Graph::State.new, nil)
    expect(result).to have_attributes({ evaluation: 6, total_rounds: 1 })
  end
end
