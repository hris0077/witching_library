require "rails_helper"

RSpec.describe "Divination", type: :request do
  context "shows the oracle's answer" do
    let(:book) { create(:book, title: "The Wonderful Wizard of Oz") }
    it "returns 1 book and answer" do
      fake = instance_double(Rag::BookAgent, run: {
          "answer" => "The archive reveals several adventuresome tomes.",
          "sources_used" => [ book.id ]
       })
      allow(Rag::BookAgent).to receive(:new).and_return(fake)
      post ask_path, params: { query: "adventures" }, as: :turbo_stream
      expect(response.body).to include(book.title)
      expect(response.body).to include("The archive reveals several adventuresome tomes.")
    end


    it "returns no books" do
      fake = instance_double(Rag::BookAgent, run: {
          "answer" => "Reached max search attempts without a confident answer.",
          "sources_used" => []
       })
      allow(Rag::BookAgent).to receive(:new).and_return(fake)
      post ask_path, params: { query: "adventures" }, as: :turbo_stream
      # expect(gateway.charge(100, '1234-5678-8765-4321')).to eq(true)
      expect(response.body).not_to include(book.title)
      expect(response.body).to include("Reached max search attempts without a confident answer.")
    end
  end
end
