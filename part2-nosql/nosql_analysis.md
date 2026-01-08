# NoSQL Analysis for FlexiMart

## Section A: Limitations of RDBMS :

The current relational database faces significant challenges with FlexiMart's expanding product catalog. Firstly, RDBMS requires a fixed schema, making it difficult to handle products with diverse attributes. Electronics require specifications like RAM, processor, and battery capacity, while fashion items need size, color, and material fields. This heterogeneity leads to either sparse tables with many NULL values or complex table structures.

Secondly, frequent schema changes are problematic. Adding new product categories (e.g., furniture, books) requires ALTER TABLE statements, potentially causing downtime. The rigid structure also struggles with nested data like customer reviews, forcing either separate review tables with complex joins or denormalization that violates normalization principles.

Thirdly, performance degrades with diverse queries. Searching across varied attributes requires multiple indexes or full-table scans. The ACID compliance, while ensuring data integrity, creates overhead for read-heavy product catalog operations where eventual consistency would suffice.

## Section B: NoSQL Benefits :

MongoDB addresses these challenges through its document-oriented architecture. The flexible schema allows each product document to have its own structure - electronics can have technical specifications while fashion items include sizing charts, all within the same collection. This eliminates NULL values and supports product diversity naturally.

Embedded documents solve the nested data problem elegantly. Customer reviews can be stored directly within product documents as arrays, enabling fast retrieval without expensive joins. This structure mirrors real-world data relationships and improves read performance significantly.

Horizontal scalability through sharding allows the catalog to grow without performance degradation. MongoDB distributes data across multiple servers, handling increased traffic and data volume efficiently. The JSON-like document structure also simplifies development, as data maps directly to application objects without complex ORM layers.

## Section C: Trade-offs :

Using MongoDB instead of MySQL introduces two key disadvantages. First, MongoDB lacks true ACID transactions across multiple documents, making complex inventory updates (e.g., deducting stock while creating orders) riskier without proper application logic. Second, JOIN operations are non-existent; related data must be embedded or retrieved through multiple queries, potentially causing data duplication.

Additionally, while flexible schemas enable rapid iteration, they can lead to inconsistent data structures if not properly managed. The learning curve for MongoDB's query language and aggregation framework is steeper than SQL for complex analytics. These trade-offs must be weighed against the benefits of schema flexibility and scalability.