module Rag
  module Tools
    class BookSearchTool
      # required :query, String, doc: "Use this tool to get answers to questions against the underlying knowledgebase."
      attr_reader :query

      def initialize(query:)
        @query = query
      end

      def self.name
        "query"
      end

      def self.description
        "Use this tool to get answers to questions against the underlying knowledgebase."
      end

      def self.as_json
        {
          type: "function",
          name: name,
          description: description,
          parameters: {
            type: "object",
            properties: {
              query: { type: "string", description: "A natural language query." }
              # books: { type: "array", description: "Ids of books for retrieval phase" },
            },
            required: [ "query" ],
            additionalProperties: false
          }
        }
      end
    end
  end
end
