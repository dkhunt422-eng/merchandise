using System;
using System.Collections.Generic;
using System.Web.UI;

namespace merchandise.Customer
{
    /// <summary>
    /// MyOrders: Code-behind class for the SilverCore Client Portal Order History view.
    /// In the ASP.NET Web Forms model, this class coordinates server-side page lifecycle execution,
    /// populates the client order ledger data structures, and configures master page layout chrome.
    /// </summary>
    public partial class MyOrders : Page
    {
        /// <summary>
        /// CustomerOrderRecord: Domain model representing an individual customer purchase order.
        /// Encapsulates order identity, transaction date, commodity description, invoice value,
        /// logistics fulfillment state, and financial settlement status.
        /// </summary>
        public class CustomerOrderRecord
        {
            /// <summary>Unique order code (e.g., ORD-8841)</summary>
            public string OrderId { get; set; }

            /// <summary>Date the order transaction occurred</summary>
            public DateTime OrderDate { get; set; }

            /// <summary>Description of bullion, granules, or silver articles ordered</summary>
            public string Description { get; set; }

            /// <summary>Total monetary amount in INR</summary>
            public decimal Amount { get; set; }

            /// <summary>Fulfillment status: "Delivered", "In Transit", or "Pending"</summary>
            public string Status { get; set; }

            /// <summary>Payment settlement status: "Paid" or "Unpaid"</summary>
            public string PaymentStatus { get; set; }

            /// <summary>CSS class for fulfillment status badge</summary>
            public string StatusBadgeClass { get; set; }

            /// <summary>CSS class for payment status badge</summary>
            public string PaymentBadgeClass { get; set; }
        }

        /// <summary>
        /// OrderList: In-memory collection of all orders placed by the current client (Priya Ornaments).
        /// In production, this would be retrieved from a relational database using an ORM or stored procedure.
        /// </summary>
        public List<CustomerOrderRecord> OrderList { get; private set; }

        /// <summary>
        /// Page_Load: Standard ASP.NET lifecycle event invoked when the page is requested.
        /// Sets up the topbar title via CustomerMaster and populates the historical orders model.
        /// </summary>
        /// <param name="sender">The source of the event.</param>
        /// <param name="e">Event arguments.</param>
        protected void Page_Load(object sender, EventArgs e)
        {
            // -------------------------------------------------------------
            // Step 1: Bind page title to CustomerMaster topbar
            // -------------------------------------------------------------
            var master = Master as CustomerMaster;
            if (master != null)
            {
                master.PageTitle = "My Orders";
            }

            // -------------------------------------------------------------
            // Step 2: Initialize realistic transaction data on initial GET
            // -------------------------------------------------------------
            if (!IsPostBack)
            {
                InitializeOrdersData();
            }
        }

        /// <summary>
        /// InitializeOrdersData: Hydrates the strongly-typed order list with 6 realistic transactions
        /// encompassing silver bars, machine chains, granules, bangle sets, and medallions.
        /// </summary>
        private void InitializeOrdersData()
        {
            OrderList = new List<CustomerOrderRecord>
            {
                new CustomerOrderRecord
                {
                    OrderId = "ORD-8841",
                    OrderDate = new DateTime(2026, 7, 28),
                    Description = "Fine Silver Bars (12kg)",
                    Amount = 36800.00m,
                    Status = "Delivered",
                    PaymentStatus = "Paid",
                    StatusBadgeClass = "badge-success",
                    PaymentBadgeClass = "badge-success"
                },
                new CustomerOrderRecord
                {
                    OrderId = "ORD-8762",
                    OrderDate = new DateTime(2026, 7, 10),
                    Description = "925 Sterling Chain Bulk",
                    Amount = 58400.00m,
                    Status = "Delivered",
                    PaymentStatus = "Paid",
                    StatusBadgeClass = "badge-success",
                    PaymentBadgeClass = "badge-success"
                },
                new CustomerOrderRecord
                {
                    OrderId = "ORD-8690",
                    OrderDate = new DateTime(2026, 6, 24),
                    Description = "Fine Silver Bar 1kg ×15",
                    Amount = 46200.00m,
                    Status = "Delivered",
                    PaymentStatus = "Unpaid",
                    StatusBadgeClass = "badge-success",
                    PaymentBadgeClass = "badge-danger"
                },
                new CustomerOrderRecord
                {
                    OrderId = "ORD-8601",
                    OrderDate = new DateTime(2026, 6, 5),
                    Description = "Silver Granules 8kg",
                    Amount = 77800.00m,
                    Status = "Delivered",
                    PaymentStatus = "Unpaid",
                    StatusBadgeClass = "badge-success",
                    PaymentBadgeClass = "badge-danger"
                },
                new CustomerOrderRecord
                {
                    OrderId = "ORD-8512",
                    OrderDate = new DateTime(2026, 5, 18),
                    Description = "925 Sterling Bracelet Set ×20",
                    Amount = 38400.00m,
                    Status = "Delivered",
                    PaymentStatus = "Paid",
                    StatusBadgeClass = "badge-success",
                    PaymentBadgeClass = "badge-success"
                },
                new CustomerOrderRecord
                {
                    OrderId = "ORD-8430",
                    OrderDate = new DateTime(2026, 4, 30),
                    Description = "Fine Silver Rounds 200oz",
                    Amount = 62000.00m,
                    Status = "Delivered",
                    PaymentStatus = "Paid",
                    StatusBadgeClass = "badge-success",
                    PaymentBadgeClass = "badge-success"
                }
            };
        }
    }
}
