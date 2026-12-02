using System;
using System.Collections.Generic;
using System.Linq;
using System.Web.UI;
using System.Web.UI.WebControls;
using merchandise.Data;

namespace merchandise.Admin
{
    /// <summary>
    /// Code-behind class for the SilverCore Executive Overview Dashboard page.
    /// Fetches live metal spot prices, inventory weight, active order counts,
    /// upcoming supplier deliveries, and recent orders directly from SilverCoreDB.
    /// </summary>
    public partial class Dashboard : Page
    {
        public SpotRateDto SilverRate { get; private set; }
        public SpotRateDto GoldRate { get; private set; }
        public SpotRateDto CopperRate { get; private set; }

        public decimal TotalStockKg { get; private set; }
        public int TotalSkus { get; private set; }
        public int ActiveOrdersCount { get; private set; }
        public int PendingOrdersCount { get; private set; }
        public int UpcomingDeliveriesCount { get; private set; }
        public string NextDeliveryText { get; private set; }

        public List<OrderDto> RecentOrders { get; private set; } = new List<OrderDto>();

        protected void Page_Load(object sender, EventArgs e)
        {
            InitializePageMetadata();
            LoadDashboardData();
        }

        private void InitializePageMetadata()
        {
            this.Title = "Overview Dashboard | SilverCore";

            string firstName = (Session["UserName"] as string ?? "Rajan Kapoor").Split(' ')[0];

            if (Master.FindControl("PageTitleLiteral") is Literal litPageTitle)
            {
                litPageTitle.Text = "Overview Dashboard";
            }

            if (Master.FindControl("PageSubtitleLiteral") is Literal litPageSubtitle)
            {
                litPageSubtitle.Text = $"Welcome back, {Server.HtmlEncode(firstName)}. Here's your live business snapshot for today.";
            }
        }

        private void LoadDashboardData()
        {
            var rates = SilverCoreRepository.GetSpotRates();
            SilverRate = rates.FirstOrDefault(r => r.Metal.Equals("SILVER", StringComparison.OrdinalIgnoreCase));
            GoldRate = rates.FirstOrDefault(r => r.Metal.Equals("GOLD", StringComparison.OrdinalIgnoreCase));
            CopperRate = rates.FirstOrDefault(r => r.Metal.Equals("COPPER", StringComparison.OrdinalIgnoreCase));

            var inventory = SilverCoreRepository.GetInventoryItems();
            TotalSkus = inventory.Count;
            TotalStockKg = Math.Round(inventory.Sum(i => (i.WeightGrams * i.StockQuantity) / 1000m), 1);

            var orders = SilverCoreRepository.GetOrders();
            RecentOrders = orders.Take(5).ToList();
            PendingOrdersCount = orders.Count(o => o.FulfillmentStatus == "Pending");
            ActiveOrdersCount = orders.Count(o => o.FulfillmentStatus == "Pending" || o.FulfillmentStatus == "In Transit");

            var suppliers = SilverCoreRepository.GetSuppliers();
            var upcoming = suppliers
                .Where(s => s.Status == "Active" && s.NextDeliveryDate.HasValue)
                .OrderBy(s => s.NextDeliveryDate.Value)
                .ToList();

            UpcomingDeliveriesCount = upcoming.Count;
            NextDeliveryText = upcoming.Count > 0
                ? $"Next: <strong>{upcoming[0].NextDeliveryDate.Value:MMM dd}</strong> &bull; {Server.HtmlEncode(upcoming[0].SupplierName.Split(' ')[0])}"
                : "No scheduled inbound deliveries";
        }
    }
}
