using System;
using System.Collections.Generic;
using System.Linq;
using System.Web.UI;

namespace merchandise.Admin
{
    /// <summary>
    /// Suppliers: Code-behind class for the SilverCore Supplier &amp; Refinery Management module.
    /// 
    /// Architecture &amp; Enterprise Concepts for Review:
    /// In an institutional silver procurement platform, supplier management controls both physical
    /// assay purity risks and financial liquidity risks. 
    /// 
    /// Key ASP.NET Web Forms Features Highlighted:
    /// 1. MasterPage Composition: Seamlessly coordinates with AdminMaster.Master by injecting
    ///    custom breadcrumb and page title literals during the Page_Load event.
    /// 2. PostBack Optimization: Utilizes '!IsPostBack' branching to ensure expensive data-fetching
    ///    operations execute exclusively during initial page assembly, reducing server overhead.
    /// 3. Strongly Typed Domain Modeling: Provides domain classes for vendor contract terms,
    ///    purity percentages, delivery lead times, and fabrication workshop capacities.
    /// </summary>
    public partial class Suppliers : Page
    {
        #region Strongly-Typed Data Models

        /// <summary>
        /// SupplierRecord: Represents a verified precious metals smelter, mint distributor, or refinery.
        /// </summary>
        public class SupplierRecord
        {
            /// <summary>Unique supplier tracking identifier (e.g., SUP-01).</summary>
            public string SupplierCode { get; set; }

            /// <summary>Corporate trade name of the refinery or trading house.</summary>
            public string SupplierName { get; set; }

            /// <summary>Geographic location, including city and state/country code.</summary>
            public string Location { get; set; }

            /// <summary>Average audited metal purity delivered across all historical shipments (e.g., 99.91%).</summary>
            public decimal AvgPurityPercentage { get; set; }

            /// <summary>Total count of completed bulk shipments fulfilled to date.</summary>
            public int CompletedShipments { get; set; }

            /// <summary>Date of most recent physical delivery received at SilverCore vault.</summary>
            public DateTime LastShipmentDate { get; set; }

            /// <summary>Date of next scheduled bullion delivery (or null if on-demand/inactive).</summary>
            public DateTime? NextDeliveryDate { get; set; }

            /// <summary>Standard settlement terms (e.g., Net 30, Net 45, Net 60, Advance).</summary>
            public string PaymentTerms { get; set; }

            /// <summary>Vendor quality and reliability audit rating on a 5.0 scale.</summary>
            public decimal Rating { get; set; }

            /// <summary>Current commercial status: Active or Inactive.</summary>
            public string Status { get; set; }

            /// <summary>Visual avatar accent color class (blue, orange, purple, red, teal).</summary>
            public string AvatarColorClass { get; set; }

            /// <summary>Primary contact representative for order dispatch.</summary>
            public string ContactPerson { get; set; }

            /// <summary>Direct telephone line for vault dispatch coordination.</summary>
            public string Phone { get; set; }

            /// <summary>Smelter facility name or workshop hall assignment.</summary>
            public string RefineryFacility { get; set; }

            /// <summary>Accredited metallurgist or QA assayer certifying purity.</summary>
            public string QaAssayer { get; set; }

            /// <summary>Monthly allocation capacity in kilograms.</summary>
            public int MonthlyCapacityKg { get; set; }
        }

        /// <summary>
        /// SupplierSummaryStats: Encapsulates aggregate supply chain KPIs.
        /// </summary>
        public class SupplierSummaryStats
        {
            public int TotalSuppliers { get; set; }
            public int ActiveSuppliers { get; set; }
            public int UpcomingDeliveriesCount { get; set; }
            public decimal AverageAssayedPurity { get; set; }
        }

        #endregion

        #region Page Properties

        /// <summary>
        /// SupplierLedger: In-memory collection of accredited silver refineries.
        /// </summary>
        public List<SupplierRecord> SupplierLedger { get; private set; }

        /// <summary>
        /// SummaryKPIs: Summary KPIs for dashboard tiles.
        /// </summary>
        public SupplierSummaryStats SummaryKPIs { get; private set; }

        #endregion

        // -----------------------------------------------------------------------
        // PROTECTED FIELD DECLARATIONS FOR .NET VALIDATION CONTROLS
        // -----------------------------------------------------------------------
        // These protected fields expose the asp:TextBox server controls declared
        // in Suppliers.aspx to this code-behind class.
        //
        // ASP.NET Web Forms binds these fields at runtime (init phase) to the
        // actual TextBox controls in the page's control tree.
        // -----------------------------------------------------------------------

        /// <summary>Supplier company name (Add Supplier modal — asp:TextBox)</summary>
        protected System.Web.UI.WebControls.TextBox txtAddSupplierName;

        /// <summary>Supplier location string (Add Supplier modal — asp:TextBox)</summary>
        protected System.Web.UI.WebControls.TextBox txtAddSupplierLocation;

        /// <summary>Primary contact person name (Add Supplier modal — asp:TextBox)</summary>
        protected System.Web.UI.WebControls.TextBox txtAddSupplierContact;

        /// <summary>Contact phone number (Add Supplier modal — asp:TextBox)</summary>
        protected System.Web.UI.WebControls.TextBox txtAddSupplierPhone;

        /// <summary>Assay purity decimal (Add Supplier modal — asp:TextBox)</summary>
        protected System.Web.UI.WebControls.TextBox txtAddSupplierPurity;

        /// <summary>Submit button for Add Supplier modal (asp:Button)</summary>
        protected System.Web.UI.WebControls.Button btnAddSupplier;

        #region Page Lifecycle Events

        /// <summary>
        /// Page_Load: Core initialization event for the Web Forms request pipeline.
        /// </summary>
        /// <param name="sender">The Page instance firing the event.</param>
        /// <param name="e">Event data.</param>
        protected void Page_Load(object sender, EventArgs e)
        {
            // Propagate title and subtitle to the master page chrome
            ConfigureMasterPageChrome();

            if (!IsPostBack)
            {
                // Populate realistic business data representing five premier silver refineries
                InitializeMockSupplierData();
                CalculateSummaryKPIs();
            }
        }

        /// <summary>
        /// btnAddSupplier_Click: Server-side handler for the Add Supplier modal submit button.
        ///
        /// VALIDATION LIFECYCLE:
        ///   1. User fills the Add Supplier form and clicks "Add Supplier" (asp:Button).
        ///   2. ASP.NET's auto-generated client-side validator JS runs instantly in the browser.
        ///      If invalid: errors display inline, modal stays open. Server is NOT contacted.
        ///   3. If client-side passes: form posts to server. ASP.NET runs server-side validators.
        ///   4. If server-side passes: Page.IsValid = true → this method runs.
        ///
        /// The check 'if (!Page.IsValid) return;' below is defence-in-depth against
        /// clients that disable JavaScript (bypassing step 2 above).
        /// </summary>
        protected void btnAddSupplier_Click(object sender, EventArgs e)
        {
            // Defence-in-depth: confirm all validators passed before proceeding
            if (!Page.IsValid)
                return;

            // Read values from asp:TextBox server controls (.Text property)
            string supplierName = (txtAddSupplierName?.Text ?? string.Empty).Trim();
            string location     = (txtAddSupplierLocation?.Text ?? string.Empty).Trim();
            string contact      = (txtAddSupplierContact?.Text ?? string.Empty).Trim();
            string phone        = (txtAddSupplierPhone?.Text ?? string.Empty).Trim();
            string purityStr    = (txtAddSupplierPurity?.Text ?? "99.90").Trim();
            decimal.TryParse(purityStr, out decimal purity);

            // In production: persist to database via Entity Framework
            //   db.Suppliers.Add(new Supplier { Name = supplierName, ... });
            //   db.SaveChanges();

            // Redirect to refresh the page and show updated supplier list
            Response.Redirect(Request.RawUrl, false);
            Context.ApplicationInstance.CompleteRequest();
        }

        #endregion

        #region Helper Methods & Domain Logic

        /// <summary>
        /// ConfigureMasterPageChrome: Updates AdminMaster topbar literals to reflect
        /// supplier relationship management context.
        /// </summary>
        private void ConfigureMasterPageChrome()
        {
            if (Master is AdminMaster adminMaster)
            {
                adminMaster.PageTitle = "Supplier Management";
                adminMaster.PageSubtitle = "Coordinate precious metal supply lines, assay quality compliance, payment terms, and delivery schedules.";
            }
        }

        /// <summary>
        /// InitializeMockSupplierData: Populates the five accredited supplier partners
        /// mandated by the business specifications.
        /// </summary>
        private void InitializeMockSupplierData()
        {
            SupplierLedger = new List<SupplierRecord>
            {
                new SupplierRecord
                {
                    SupplierCode = "SUP-01",
                    SupplierName = "Hindustan Silver Refinery",
                    Location = "Mumbai, MH",
                    AvgPurityPercentage = 99.91m,
                    CompletedShipments = 18,
                    LastShipmentDate = new DateTime(2026, 7, 31),
                    NextDeliveryDate = new DateTime(2026, 8, 14),
                    PaymentTerms = "Net 30",
                    Rating = 4.8m,
                    Status = "Active",
                    AvatarColorClass = "blue",
                    ContactPerson = "Rajesh Verma",
                    Phone = "+91 98200 44881",
                    RefineryFacility = "Mumbai Central Refinery Unit #3",
                    QaAssayer = "Dr. S. Nambiar",
                    MonthlyCapacityKg = 1500
                },
                new SupplierRecord
                {
                    SupplierCode = "SUP-02",
                    SupplierName = "Jaipur Metal Works",
                    Location = "Jaipur, RJ",
                    AvgPurityPercentage = 99.84m,
                    CompletedShipments = 11,
                    LastShipmentDate = new DateTime(2026, 7, 22),
                    NextDeliveryDate = new DateTime(2026, 8, 20),
                    PaymentTerms = "Net 45",
                    Rating = 4.5m,
                    Status = "Active",
                    AvatarColorClass = "orange",
                    ContactPerson = "Anil Singhania",
                    Phone = "+91 98100 22334",
                    RefineryFacility = "Amber Industrial Smelting Hall",
                    QaAssayer = "P. C. Sharma",
                    MonthlyCapacityKg = 850
                },
                new SupplierRecord
                {
                    SupplierCode = "SUP-03",
                    SupplierName = "GlobalSilver Imports B.V.",
                    Location = "Amsterdam, NL",
                    AvgPurityPercentage = 99.97m,
                    CompletedShipments = 6,
                    LastShipmentDate = new DateTime(2026, 7, 15),
                    NextDeliveryDate = new DateTime(2026, 9, 1),
                    PaymentTerms = "Net 60",
                    Rating = 4.9m,
                    Status = "Active",
                    AvatarColorClass = "purple",
                    ContactPerson = "Jan van der Meer",
                    Phone = "+31 20 555 0182",
                    RefineryFacility = "Schiphol Bonded Vault Section",
                    QaAssayer = "Dr. E. Kramer",
                    MonthlyCapacityKg = 2500
                },
                new SupplierRecord
                {
                    SupplierCode = "SUP-04",
                    SupplierName = "Ahmedabad Smelters Ltd.",
                    Location = "Ahmedabad, GJ",
                    AvgPurityPercentage = 99.71m,
                    CompletedShipments = 4,
                    LastShipmentDate = new DateTime(2026, 6, 30),
                    NextDeliveryDate = null,
                    PaymentTerms = "Advance",
                    Rating = 3.9m,
                    Status = "Inactive",
                    AvatarColorClass = "red",
                    ContactPerson = "Kirit Patel",
                    Phone = "+91 99000 77112",
                    RefineryFacility = "Naroda Smelting Line 1",
                    QaAssayer = "M. D. Shah",
                    MonthlyCapacityKg = 400
                },
                new SupplierRecord
                {
                    SupplierCode = "SUP-05",
                    SupplierName = "Perth Mint Distribution",
                    Location = "Perth, WA",
                    AvgPurityPercentage = 99.99m,
                    CompletedShipments = 9,
                    LastShipmentDate = new DateTime(2026, 7, 28),
                    NextDeliveryDate = new DateTime(2026, 8, 25),
                    PaymentTerms = "Net 30",
                    Rating = 5.0m,
                    Status = "Active",
                    AvatarColorClass = "teal",
                    ContactPerson = "Callum O'Connor",
                    Phone = "+61 8 9421 7222",
                    RefineryFacility = "Hay Street Bullion Hall",
                    QaAssayer = "G. Sutherland",
                    MonthlyCapacityKg = 3000
                }
            };
        }

        /// <summary>
        /// CalculateSummaryKPIs: Uses LINQ queries to aggregate operational metrics:
        /// 1. Total count of enrolled suppliers.
        /// 2. Count of active contracts.
        /// 3. Upcoming shipments scheduled.
        /// 4. Weighted or arithmetic average assay purity percentage.
        /// </summary>
        private void CalculateSummaryKPIs()
        {
            if (SupplierLedger == null || !SupplierLedger.Any())
            {
                SummaryKPIs = new SupplierSummaryStats();
                return;
            }

            SummaryKPIs = new SupplierSummaryStats
            {
                TotalSuppliers = SupplierLedger.Count,
                ActiveSuppliers = SupplierLedger.Count(s => s.Status == "Active"),
                UpcomingDeliveriesCount = SupplierLedger.Count(s => s.NextDeliveryDate.HasValue),
                AverageAssayedPurity = Math.Round(SupplierLedger.Average(s => s.AvgPurityPercentage), 2)
            };
        }

        #endregion
    }
}
