class DivinationController < ApplicationController
  allow_unauthenticated_access only: %i[ home consult ]

  USE_RAG_BOOK_AGENT = true
  USE_RAG_BOOK_GRAPH = false
  def home
  end

  def consult
    @query = divination_params.strip.squeeze(" ").downcase
    @books = []

    if @query.present?
      if USE_RAG_BOOK_AGENT
        raw_args = { query: @query }.to_json
        book_search_result = Rag::BookAgent.new(raw_args).run
        @response = book_search_result["answer"]
        @books = Book.where(id: book_search_result["sources_used"])
      elsif USE_RAG_BOOK_GRAPH

      else
        @books = retrieve_books_for(@query)

        if @books.present?
          prompt = Ai::PromptBuilder.for(query: @query, books: @books)

          @response = Ai::LlmClient.call(
            query: @query,
            source_sentence: prompt[:source_sentence],
            sentences: prompt[:sentences]
          )
        end
      end
    end

    respond_to do |format|
      flash.now[:alert] =  "The oracle has spoken. Wisdom flows from the ancient tomes."
      format.turbo_stream
      format.html { render :home }
    end

  rescue Ai::Error => e
    Rails.logger.error("LLM failed: #{e.message}")
    @books = []
    flash.now[:alert] =  "The hut falls silent. The connection to the archives is broken. Please try again, seeker."
    respond_to do |format|
      format.turbo_stream { render :consult }
      format.html { render :home }
    end
  end

  def divination_params
    params.expect(:query)
  end

  def retrieve_books_for(query)
    embedding = Rails.cache.fetch(Digest::MD5.hexdigest(query), expires_in: 1.day) do
      # Only executed if the cache does not already have a value for this key
      Rails.logger.info("Crunching the numbers...")
      result = Ai::EmbeddingProvider.new(sentences: [ query ]).generate_embeddings
      result.dig("embedding", 0)
    end
    Book.nearest_to(embedding).limit(3)
  end
end
