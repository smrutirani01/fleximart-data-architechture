// mongodb_operations.js

print("==========================================");
print("FLEXIMART - MONGODB OPERATIONS (PART 2)");
print("==========================================");

// Switching to fleximart database
db = db.getSiblingDB('fleximart');

print("\n✓ Connected to database: " + db.getName());
print("✓ Collection: products (" + db.products.countDocuments() + " documents)");

// ============================================
// OPERATION 1: Data Already Loaded (via mongoimport)
// ============================================
print("\n[OPERATION 1] DATA LOADING STATUS");
print("-----------------------------------");
var totalProducts = db.products.countDocuments();
var categories = db.products.distinct("category");
print("✓ Products loaded: " + totalProducts);
print("✓ Categories found: " + categories.join(", "));
print("✓ Sample product IDs: " + db.products.distinct("product_id").slice(0, 3).join(", "));

// ============================================
// OPERATION 2: Basic Query
// Find all products in "Electronics" category with price < 50000
// ============================================
print("\n[OPERATION 2] BASIC QUERY: Electronics under ₹50,000");
print("---------------------------------------------------");
print("Query: {category: 'Electronics', price: {$lt: 50000}}");
print("Fields: {name: 1, price: 1, stock: 1, _id: 0}");

var electronicsQuery = db.products.find(
    { 
        category: "Electronics", 
        price: { $lt: 50000 }
    },
    {
        _id: 0,
        product_id: 1,
        name: 1,
        price: 1,
        stock: 1
    }
).sort({ price: 1 });

var electronicsResults = electronicsQuery.toArray();
print("\n✓ Found " + electronicsResults.length + " electronics products under ₹50,000:");
print("");

electronicsResults.forEach(function(product, index) {
    print((index + 1) + ". " + product.name);
    print("   ID: " + product.product_id + ", Price: ₹" + product.price + ", Stock: " + product.stock);
});

// ============================================
// OPERATION 3: Review Analysis
// Find products with average rating >= 4.0
// ============================================
print("\n[OPERATION 3] REVIEW ANALYSIS: Products with avg rating ≥ 4.0");
print("------------------------------------------------------------");
print("Using aggregation pipeline to calculate average ratings");

var highRatedProducts = db.products.aggregate([
    // Add average rating field
    {
        $addFields: {
            avg_rating: {
                $cond: {
                    if: { $isArray: "$reviews" },
                    then: { $avg: "$reviews.rating" },
                    else: 0
                }
            },
            review_count: {
                $cond: {
                    if: { $isArray: "$reviews" },
                    then: { $size: "$reviews" },
                    else: 0
                }
            }
        }
    },
    // Filter for high-rated products with at least 1 review
    {
        $match: {
            avg_rating: { $gte: 4.0 },
            review_count: { $gt: 0 }
        }
    },
    // Format output
    {
        $project: {
            _id: 0,
            product_id: 1,
            name: 1,
            category: 1,
            avg_rating: { $round: ["$avg_rating", 2] },
            review_count: 1
        }
    },
    // Sort by rating descending
    { $sort: { avg_rating: -1 } }
]).toArray();

print("\n✓ Found " + highRatedProducts.length + " highly-rated products (avg rating ≥ 4.0):");
print("");

highRatedProducts.forEach(function(product, index) {
    print((index + 1) + ". " + product.name);
    print("   ID: " + product.product_id + ", Category: " + product.category);
    print("   Avg Rating: " + product.avg_rating + " (" + product.review_count + " reviews)");
});

// ============================================
// OPERATION 4: Update Operation
// Add new review to product "ELEC001"
// ============================================
print("\n[OPERATION 4] UPDATE OPERATION: Add Review to ELEC001");
print("----------------------------------------------------");

// First, check current reviews count
var beforeUpdate = db.products.findOne(
    { product_id: "ELEC001" },
    { name: 1, reviews: 1 }
);

print("Before update:");
print("- Product: " + beforeUpdate.name);
print("- Current reviews: " + (beforeUpdate.reviews ? beforeUpdate.reviews.length : 0));

// Add new review
var newReview = {
    user_id: "U999",
    username: "AssignmentReviewer",
    rating: 4,
    comment: "Excellent product for the assignment demonstration! Good camera and performance.",
    date: new Date().toISOString().split('T')[0]  // Current date
};

var updateResult = db.products.updateOne(
    { product_id: "ELEC001" },
    {
        $push: { reviews: newReview },
        $currentDate: { updated_at: true }
    }
);

print("\n✓ Update result:");
print("   Matched: " + updateResult.matchedCount + " document(s)");
print("   Modified: " + updateResult.modifiedCount + " document(s)");

// Verify the update
var afterUpdate = db.products.findOne(
    { product_id: "ELEC001" },
    { name: 1, reviews: { $slice: -1 } }  // Get only the last review
);

print("\n✓ New review added:");
print("   User: " + afterUpdate.reviews[0].username);
print("   Rating: " + afterUpdate.reviews[0].rating);
print("   Comment: " + afterUpdate.reviews[0].comment);
print("   Date: " + afterUpdate.reviews[0].date);

// ============================================
// OPERATION 5: Complex Aggregation
// Calculate average price by category
// ============================================
print("\n[OPERATION 5] COMPLEX AGGREGATION: Category Price Analysis");
print("----------------------------------------------------------");

var categoryAnalysis = db.products.aggregate([
    // Group by category
    {
        $group: {
            _id: "$category",
            avg_price: { $avg: "$price" },
            product_count: { $sum: 1 },
            total_stock: { $sum: "$stock" },
            min_price: { $min: "$price" },
            max_price: { $max: "$price" }
        }
    },
    // Format output
    {
        $project: {
            _id: 0,
            category: "$_id",
            avg_price: { $round: ["$avg_price", 2] },
            product_count: 1,
            total_stock: 1,
            price_range: {
                $concat: [
                    { $toString: "$min_price" },
                    " - ",
                    { $toString: "$max_price" }
                ]
            }
        }
    },
    // Sort by average price descending
    { $sort: { avg_price: -1 } }
]).toArray();

print("\n✓ Category Analysis Results:");
print("");

categoryAnalysis.forEach(function(category, index) {
    print((index + 1) + ". CATEGORY: " + category.category.toUpperCase());
    print("   • Average Price: ₹" + category.avg_price);
    print("   • Products: " + category.product_count + " items");
    print("   • Total Stock: " + category.total_stock + " units");
    print("   • Price Range: ₹" + category.price_range);
    print("");
});

print("==========================================");
print("OPERATIONS SUMMARY");
print("==========================================");

var summary = {
    "Total Products": db.products.countDocuments(),
    "Categories": db.products.distinct("category").length,
    "Electronics < ₹50k": electronicsResults.length,
    "High Rated Products (≥4.0)": highRatedProducts.length,
    "Reviews Added": updateResult.modifiedCount,
    "Categories Analyzed": categoryAnalysis.length
};

for (var key in summary) {
    print(key + ": " + summary[key]);
}

print("\n✓ All 5 MongoDB operations completed successfully!");
print("==========================================");