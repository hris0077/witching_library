# == Schema Information
#
# Table name: books
#
#  id           :bigint           not null, primary key
#  cover_image  :string
#  description  :string
#  embedding    :vector(384)
#  isbn         :integer
#  published_at :integer
#  title        :string
#  created_at   :datetime         not null
#  updated_at   :datetime         not null
#  author_id    :bigint           not null
#  gutenberg_id :integer
#
# Indexes
#
#  index_books_on_author_id  (author_id)
#
# Foreign Keys
#
#  fk_rails_...  (author_id => authors.id)
#
require 'rails_helper'

RSpec.describe Book, type: :model do
  subject { build(:book) }

  it "is valid" do
    expect(subject).to be_valid
  end

  it { is_expected.to belong_to(:author) }

  # One describe "#similar_books" block.
  # Three books with handmade vectors: the book, a close one, a far one.
  # Three examples: close before far, not itself, empty when there's no embedding.

  describe "#similar_books" do
    let(:emb1) { Array.new(384, 0.0).tap { _1[0] = 1.0 } }
    let(:emb2) do
      Array.new(384, 0.0).tap do |e|
        e[0] = 0.9
        e[1] = 0.1
      end
    end

    let(:emb3) { Array.new(384, 0.0).tap { _1[1] = 1.0 } }
    context "when there is close one and one far one book" do
      let!(:book1) { create(:book, embedding: emb1) }
      let!(:book2) { create(:book, embedding: emb2) }
      let!(:book3) { create(:book, embedding: emb3) }

      it "returns the closest book first" do
        expect(book1.similar_books).to eq([ book2, book3 ])
      end
    end

    context "when the same book id is not included in the result" do
      let!(:book1) { create(:book, embedding: emb1) }
      let!(:book2) { create(:book, embedding: emb2) }
      let!(:book3) { create(:book, embedding: nil) }

      it "does not include the book id itself" do
        expect(book1.similar_books).not_to include(book1)
      end
    end

    context "when books without embeddings are skipped" do
      let!(:book) { create(:book, embedding: nil) }
      it "returns nothing when the book has no embedding" do
        expect(book.similar_books).to be_empty
      end
    end
  end

  describe ".nearest_to" do
    let(:emb1) { Array.new(384, 0.0).tap { _1[0] = 1.0 } }
    let(:emb2) do
      Array.new(384, 0.0).tap do |e|
        e[0] = 0.9
        e[1] = 0.1
      end
    end


    let(:emb3) do
      Array.new(384, 0.0).tap do |e|
        e[0] = 0.5
        e[1] = 0.5
      end
    end
    let(:emb4) { Array.new(384, 0.0).tap { _1[1] = 1.0 } }
    let(:query) { Array.new(384, 0.0).tap { _1[0] = 1.0 } }
    context "finds 3 nearest books" do
      let!(:book1) { create(:book, embedding: emb1) }
      let!(:book2) { create(:book, embedding: emb2) }
      let!(:book3) { create(:book, embedding: emb3) }
      let!(:book4) { create(:book, embedding: emb4) }
      it "expects a list of nearest books" do
        expect(Book.nearest_to(query)).to eq([ book1, book2, book3 ])
      end
    end

    context "skips books without an embedding" do
      let!(:book1) { create(:book, embedding: emb1) }
      let!(:book2) { create(:book, embedding: emb2) }
      let!(:book3) { create(:book, embedding: nil) }
      it "skips one book" do
        expect(Book.nearest_to(query)).not_to include(book3)
      end
    end
  end
end
