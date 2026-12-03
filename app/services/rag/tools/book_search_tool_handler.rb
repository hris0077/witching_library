module Rag
  module Tools
    class BookSearchToolHandler
      def self.call(raw_args)
        params = BookSearchTool.new(**JSON.parse(raw_args, symbolize_names: true))
          # embedding = Rails.cache.fetch(Digest::MD5.hexdigest(query), expires_in: 1.day) do
          # Only executed if the cache does not already have a value for this key
          Rails.logger.info("Crunching the numbers...")
          result = Ai::EmbeddingProvider.new(sentences: [ params.query ]).generate_embeddings
          embedding = result.dig("embedding", 0)
        # end
        books = Book.nearest_to(embedding).limit(3)

        # books.map(&:description).join("\n---\n")
        books.map { |b| "id: #{b.id}\ntitle: #{b.title}\n#{b.description}" }.join("\n---\n")
      end
    end
  end
end
