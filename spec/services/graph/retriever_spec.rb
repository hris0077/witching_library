require "rails_helper"

RSpec.describe Graph::Retriever do
  it "adds the found documents to the state" do
    retriever = described_class.new(name: :retriever)
    result = retriever.call(Graph::State.new, nil)
    expect(result).to have_attributes({ documents: [ "Lord Of the rings" ], total_rounds: 1 })
  end
end
