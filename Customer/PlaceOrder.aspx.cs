using System;
using System.Collections.Generic;
using System.Web.UI;

namespace merchandise.Customer
{
    /// <summary>
    /// PlaceOrder: Code-behind class for the SilverCore Client Wholesale Order Desk.
    /// In the ASP.NET Web Forms paradigm, this class acts as the backend page controller,
    /// populating the catalog data model, setting up Master Page chrome titles,
    /// and providing the foundation for server-side order processing and inventory verification.
    /// </summary>
    public partial class PlaceOrder : Page
    {
        /// <summary>
        /// CatalogProduct: Domain entity representing a product available in the bullion catalog.
        /// Captures SKU identification, title, purity specifications, unit wholesale price,
        /// stock quantity available in the security vault, and category classification.
        /// </summary>
        public class CatalogProduct
        {
            /// <summary>Unique SKU code (e.g., SLV-0041)</summary>
            public string Sku { get; set; }

            /// <summary>Product display title</summary>
            public string Name { get; set; }

            /// <summary>Weight and metal fineness specification (e.g., 1000g · 999 Fine)</summary>
            public string Specification { get; set; }

            /// <summary>Wholesale unit price in INR</summary>
            public decimal UnitPrice { get; set; }

            /// <summary>Available stock quantity in warehouse vaults</summary>
            public int AvailableStock { get; set; }

            /// <summary>Category grouping: Bullion, Jewelry, Utensils, Coins, or Granules</summary>
            public string Category { get; set; }

            /// <summary>Display emoji for visual representation</summary>
            public string IconEmoji { get; set; }

            /// <summary>Flag indicating low inventory levels</summary>
            public bool IsLowStock { get; set; }
        }

        /// <summary>
        /// ProductCatalog: In-memory collection of all 9 wholesale silver catalog items.
        /// In production, this would be retrieved from the central inventory database.
        /// </summary>
        public List<CatalogProduct> ProductCatalog { get; private set; }

        /// <summary>
        /// Page_Load: Standard ASP.NET lifecycle event invoked when the page is requested.
        /// Binds the topbar title via CustomerMaster and initializes the catalog collection.
        /// </summary>
        /// <param name="sender">The source of the event.</param>
        /// <param name="e">Event data passed by the ASP.NET runtime.</param>
        protected void Page_Load(object sender, EventArgs e)
        {
            // -------------------------------------------------------------
            // Step 1: Assign topbar page title via the CustomerMaster master page
            // -------------------------------------------------------------
            var master = Master as CustomerMaster;
            if (master != null)
            {
                master.PageTitle = "Place an Order";
            }

            // -------------------------------------------------------------
            // Step 2: Hydrate wholesale inventory catalog on initial load
            // -------------------------------------------------------------
            if (!IsPostBack)
            {
                InitializeCatalog();
            }
        }

        /// <summary>
        /// InitializeCatalog: Populates the strongly-typed list with all 9 standard
        /// silver products matching the client portal design requirements.
        /// </summary>
        private void InitializeCatalog()
        {
            ProductCatalog = new List<CatalogProduct>
            {
                new CatalogProduct
                {
                    Sku = "SLV-0041",
                    Name = "999 Fine Silver Bar 1kg",
                    Specification = "1000g · 999 Fine",
                    UnitPrice = 308.00m,
                    AvailableStock = 284,
                    Category = "Bullion",
                    IconEmoji = "🥈",
                    IsLowStock = false
                },
                new CatalogProduct
                {
                    Sku = "SLV-0042",
                    Name = "999 Fine Silver Bar 500g",
                    Specification = "500g · 999 Fine",
                    UnitPrice = 154.00m,
                    AvailableStock = 512,
                    Category = "Bullion",
                    IconEmoji = "🥈",
                    IsLowStock = false
                },
                new CatalogProduct
                {
                    Sku = "SLV-0043",
                    Name = "925 Sterling Chain–18\"",
                    Specification = "12g · 925 Sterling",
                    UnitPrice = 132.00m,
                    AvailableStock = 18,
                    Category = "Jewelry",
                    IconEmoji = "💍",
                    IsLowStock = true
                },
                new CatalogProduct
                {
                    Sku = "SLV-0044",
                    Name = "925 Sterling Bracelet Set",
                    Specification = "28g · 925 Sterling",
                    UnitPrice = 196.00m,
                    AvailableStock = 94,
                    Category = "Jewelry",
                    IconEmoji = "💍",
                    IsLowStock = false
                },
                new CatalogProduct
                {
                    Sku = "SLV-0045",
                    Name = "Dinner Spoon Set 6pc",
                    Specification = "180g · 800 Silver",
                    UnitPrice = 320.00m,
                    AvailableStock = 7,
                    Category = "Utensils",
                    IconEmoji = "🍴",
                    IsLowStock = true
                },
                new CatalogProduct
                {
                    Sku = "SLV-0046",
                    Name = "1oz Silver Eagle Coin",
                    Specification = "31.1g · 999 Fine",
                    UnitPrice = 39.00m,
                    AvailableStock = 640,
                    Category = "Coins",
                    IconEmoji = "🪙",
                    IsLowStock = false
                },
                new CatalogProduct
                {
                    Sku = "SLV-0047",
                    Name = "Fine Silver Granules",
                    Specification = "per kg · 999.9 Fine",
                    UnitPrice = 1156.00m,
                    AvailableStock = 38,
                    Category = "Granules",
                    IconEmoji = "✨",
                    IsLowStock = false
                },
                new CatalogProduct
                {
                    Sku = "SLV-0049",
                    Name = "Filigree Pendant",
                    Specification = "5g · 925 Sterling",
                    UnitPrice = 70.00m,
                    AvailableStock = 211,
                    Category = "Jewelry",
                    IconEmoji = "💍",
                    IsLowStock = false
                },
                new CatalogProduct
                {
                    Sku = "SLV-0050",
                    Name = "999 Fine Silver Round 1oz",
                    Specification = "31.1g · 999 Fine",
                    UnitPrice = 39.00m,
                    AvailableStock = 1200,
                    Category = "Coins",
                    IconEmoji = "🪙",
                    IsLowStock = false
                }
            };
        }
    }
}
