require "rails_helper"

RSpec.describe Graph::CompiledGraph do
  it "pauses for a person and finishes after approval" do
    graph = described_class.new(
      nodes: {
        writer: Graph::Writer.new(name: :writer),
        human_review: Graph::HumanReview.new(name: :human_review)
      },
      routers: {
        Workflow::START => ->(_state) { :writer },
        writer: ->(_state) { :human_review },
        human_review: ->(_state) { Workflow::FINISH }
      },
      allowed: {},
      checkpointer: Graph::MemorySaver.new
    )
    first = graph.run(Graph::State.new, thread_id: "thread-1")
    expect(first).to be_a(Graph::Result::Paused)

    second = graph.run(nil, thread_id: "thread-1", answer: { decision: :approve })
    expect(second).to be_a(Graph::Result::Finished)
    expect(second.state.human_decision).to eq(:approve)
  end

  it "raises a clear error when the router returns an unknown node" do
    graph = described_class.new(
      nodes: {},
      routers: { Workflow::START => ->(_state) { nil } },
      allowed: {},
      checkpointer: Graph::MemorySaver.new
    )

    expect { graph.run(Graph::State.new, thread_id: "example2") }.to raise_error(Graph::UnknownNode)
  end
end
