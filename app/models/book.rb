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
class Book < ApplicationRecord
  belongs_to :author
  has_and_belongs_to_many :categories

  has_neighbors :embedding

  # scope :nearest_to, ->(vector, limit: 3) {
  #   vector_sql = "[#{vector.join(',')}]"
  #   select("books.*, (1 - (embedding <=> '#{vector_sql}')) AS similarity")
  #      .order("similarity DESC")
  #      .limit(limit)
  #      .includes(:author)
  # }
  # (1.0 × 0.9) / (1.0 × √(0.9² + 0.1²)) = 0.9 / 0.9055 ≈ 0.994

  scope :nearest_to, ->(vector) {
    nearest_neighbors(:embedding, vector, distance: "cosine")
      .includes(:author).limit(3)
  }

  def similar_books
    nearest_neighbors(:embedding, distance: "cosine").limit(3)
  end

  # def similarity
  #   return unless has_attribute?(:neighbor_distance)

  #   (1 - neighbor_distance).round(2)
  # end
end
