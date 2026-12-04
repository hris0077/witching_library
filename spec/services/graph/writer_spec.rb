require "rails_helper"

RSpec.describe Graph::Writer do
  subject(:writer) { described_class.new(name: :writer) }
  it "add summary to state without human feedback" do
    result = writer.call(Graph::State.new, nil)
    expect(result).to have_attributes({ summary: "Resume of listed books and mood", total_rounds: 1 })
  end

  it "add summary to state with human feedback" do
    result = writer.call(Graph::State.new(human_feedback: "make it shorter"), nil)
    expect(result).to have_attributes({ summary: "Resume of listed books and mood (revised: make it shorter)", total_rounds: 1 })
  end
end
