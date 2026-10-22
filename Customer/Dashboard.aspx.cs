using System;
using System.Collections.Generic;
using System.Web.UI;

namespace merchandise.Customer
{
    /// <summary>
    /// Dashboard: Code-behind class for the SilverCore Client Portal Dashboard view.
    /// In the ASP.NET Web Forms model, this class handles the server-side lifecycle events
    /// for the customer landing page. It initializes client session data, coordinates header
    /// settings with the CustomerMaster layout, and exposes strongly-typed view models.
    /// </summary>
    public partial class Dashboard : Page
    {
        /// <summary>
        /// CustomerRecentOrder: Represents an individual order transaction displayed
        /// in the client dashboard's recent orders table.
        /// </summary>
        public class CustomerRecentOrder
        {
            /// <summary>Order reference number (e.g., ORD-8841)</summary>
            public string OrderId { get; set; }

            /// <summary>Date the order was placed or confirmed</summary>
            public DateTime OrderDate { get; set; }

            /// <summary>Total monetary value of the order in INR</summary>
            public decimal Amount { get; set; }

            /// <summary>Current fulfillment status (e.g., "Delivered", "In Transit", "Processing")</summary>
            public string Status { get; set; }

            /// <summary>CSS class applied to the status badge for consistent design system coloring</summary>
            public string BadgeClass { get; set; }
        }

        /// <summary>
        /// RecentOrders: In-memory collection of the 5 most recent orders for Priya Ornaments.
        /// In an enterprise deployment, this data would be fetched asynchronously via an OrderService or DbContext.
        /// </summary>
        public List<CustomerRecentOrder> RecentOrders { get; private set; }

        /// <summary>
        /// Page_Load: Standard ASP.NET Page Lifecycle handler triggered on every HTTP request.
        /// Sets up the page chrome, binds the topbar title, and hydrates view models.
        /// </summary>
        /// <param name="sender">The Page instance dispatching the event.</param>
        /// <param name="e">Event data passed by the ASP.NET runtime.</param>
        protected void Page_Load(object sender, EventArgs e)
        {
            // -------------------------------------------------------------
            // Step 1: Assign topbar page title via the CustomerMaster master page
            // -------------------------------------------------------------
            // Access the strongly-typed master page property to render the title in the topbar
            var master = Master as CustomerMaster;
            if (master != null)
            {
                master.PageTitle = "My Dashboard";
            }

            // -------------------------------------------------------------
            // Step 2: Initialize mock order data on initial non-postback load
            // -------------------------------------------------------------
            if (!IsPostBack)
            {
                InitializeRecentOrders();
            }
        }

        /// <summary>
        /// InitializeRecentOrders: Populates the strongly-typed list with realistic historical
        /// transactions matching the specifications of the customer portal design.
        /// </summary>
        private void InitializeRecentOrders()
        {
            RecentOrders = new List<CustomerRecentOrder>
            {
                new CustomerRecentOrder
                {
                    OrderId = "ORD-8841",
                    OrderDate = new DateTime(2026, 7, 28),
                    Amount = 35800.00m,
                    Status = "Delivered",
                    BadgeClass = "badge-success"
                },
                new CustomerRecentOrder
                {
                    OrderId = "ORD-8762",
                    OrderDate = new DateTime(2026, 7, 10),
                    Amount = 58400.00m,
                    Status = "Delivered",
                    BadgeClass = "badge-success"
                },
                new CustomerRecentOrder
                {
                    OrderId = "ORD-8690",
                    OrderDate = new DateTime(2026, 6, 24),
                    Amount = 46200.00m,
                    Status = "Delivered",
                    BadgeClass = "badge-success"
                },
                new CustomerRecentOrder
                {
                    OrderId = "ORD-8601",
                    OrderDate = new DateTime(2026, 6, 5),
                    Amount = 77800.00m,
                    Status = "Delivered",
                    BadgeClass = "badge-success"
                },
                new CustomerRecentOrder
                {
                    OrderId = "ORD-8512",
                    OrderDate = new DateTime(2026, 5, 18),
                    Amount = 38400.00m,
                    Status = "Delivered",
                    BadgeClass = "badge-success"
                }
            };
        }
    }
}
