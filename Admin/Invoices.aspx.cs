using System;
using System.Collections.Generic;
using System.Web.UI;

namespace merchandise.Admin
{
    /// <summary>
    /// Invoices: Code-behind class for the Invoices & Billing management view.
    /// In ASP.NET Web Forms architecture, this code-behind acts as the Controller / Page Model,
    /// managing lifecycle events (Page_Load), exposing data models for child views, and interfacing
    /// with the AdminMaster layout page to dynamically adjust page chrome and titles.
    /// </summary>
    public partial class Invoices : Page
    {
        /// <summary>
        /// InvoiceRecord: Represents a strongly-typed domain model for financial invoices.
        /// Encapsulates billing metadata, debtor identification, line item summaries,
        /// transaction timestamps, and visual badge classification for UI presentation.
        /// </summary>
        public class InvoiceRecord
        {
            /// <summary>Unique invoice identifier (e.g., INV-1001)</summary>
            public string InvoiceId { get; set; }

            /// <summary>Client or debtor business entity name</summary>
            public string ClientName { get; set; }

            /// <summary>Unique client code and geographical location descriptor</summary>
            public string ClientLocation { get; set; }

            /// <summary>Summary description of silver bullion or jewelry line items</summary>
            public string ItemsDescription { get; set; }

            /// <summary>Date the invoice was officially executed</summary>
            public DateTime InvoiceDate { get; set; }

            /// <summary>Grand total payable in Indian Rupees (INR)</summary>
            public decimal Amount { get; set; }

            /// <summary>Payment settlement status: "Paid", "Pending", or "Overdue"</summary>
            public string Status { get; set; }

            /// <summary>CSS class for badge rendering (e.g., "badge-success", "badge-warning", "badge-danger")</summary>
            public string BadgeClass { get; set; }
        }

        /// <summary>
        /// InvoiceList: In-memory collection of realistic invoice mock records.
        /// In production environments, this collection is populated from a SQL Server or Entity Framework data repository.
        /// </summary>
        public List<InvoiceRecord> InvoiceList { get; private set; }

        /// <summary>
        /// Page_Load: Standard ASP.NET lifecycle event invoked when the web form is requested.
        /// Here we configure the master page headers, initialize mock billing records,
        /// and ensure postbacks preserve relevant state.
        /// </summary>
        /// <param name="sender">The source of the event (the Invoices page instance).</param>
        /// <param name="e">Event arguments containing execution context.</param>
        protected void Page_Load(object sender, EventArgs e)
        {
            // -------------------------------------------------------------
            // Step 1: Configure Master Page visual headings dynamically
            // -------------------------------------------------------------
            // Cast the Page.Master reference to our custom AdminMaster type to set strongly-typed properties
            var master = Master as AdminMaster;
            if (master != null)
            {
                master.PageTitle = "Invoices";
                master.PageSubtitle = "Manage client billing, tax invoices, payment receipts, and GST ledgers";
            }

            // -------------------------------------------------------------
            // Step 2: Initialize realistic sample ledger data on initial GET
            // -------------------------------------------------------------
            if (!IsPostBack)
            {
                InitializeInvoiceData();
            }
        }

        /// <summary>
        /// InitializeInvoiceData: Instantiates and populates the strongly-typed invoice ledger.
        /// Provides realistic sample invoices reflecting bullion bars, sterling jewelry,
        /// silver granules, and tableware orders across diverse Indian wholesale clients.
        /// </summary>
        private void InitializeInvoiceData()
        {
            InvoiceList = new List<InvoiceRecord>
            {
                new InvoiceRecord
                {
                    InvoiceId = "INV-1001",
                    ClientName = "Priya Ornaments",
                    ClientLocation = "Client #C-102X · Mumbai",
                    ItemsDescription = "925 Sterling Chain ×10, Filigree Pendant ×20",
                    InvoiceDate = new DateTime(2026, 7, 28),
                    Amount = 2720.00m,
                    Status = "Paid",
                    BadgeClass = "badge-success"
                },
                new InvoiceRecord
                {
                    InvoiceId = "INV-1002",
                    ClientName = "S.K. Bullion Corp.",
                    ClientLocation = "Client #C-104B · Delhi",
                    ItemsDescription = "999 Fine Silver Bar 1kg ×40",
                    InvoiceDate = new DateTime(2026, 7, 22),
                    Amount = 127744.00m,
                    Status = "Paid",
                    BadgeClass = "badge-success"
                },
                new InvoiceRecord
                {
                    InvoiceId = "INV-1003",
                    ClientName = "Anand Jewellers",
                    ClientLocation = "Client #C-108A · Ahmedabad",
                    ItemsDescription = "925 Sterling Bracelet Set ×12",
                    InvoiceDate = new DateTime(2026, 8, 1),
                    Amount = 24216.00m,
                    Status = "Pending",
                    BadgeClass = "badge-warning"
                },
                new InvoiceRecord
                {
                    InvoiceId = "INV-1004",
                    ClientName = "Nakoda Silver",
                    ClientLocation = "Client #C-112Z · Surat",
                    ItemsDescription = "Fine Silver Granules 5kg",
                    InvoiceDate = new DateTime(2026, 7, 10),
                    Amount = 59756.00m,
                    Status = "Overdue",
                    BadgeClass = "badge-danger"
                },
                new InvoiceRecord
                {
                    InvoiceId = "INV-1005",
                    ClientName = "Heritage Silverware",
                    ClientLocation = "Client #C-119F · Jaipur",
                    ItemsDescription = "Dinner Spoon Set ×6, Tea Service ×2",
                    InvoiceDate = new DateTime(2026, 7, 30),
                    Amount = 14896.00m,
                    Status = "Paid",
                    BadgeClass = "badge-success"
                }
            };
        }
    }
}
