using System;
using System.Collections.Generic;
using System.Linq;
using System.Web.Script.Serialization;
using System.Web.UI;
using System.Web.UI.WebControls;
using merchandise.Data;

namespace merchandise.Customer
{
    /// <summary>
    /// PlaceOrder: Code-behind class for the SilverCore Client Wholesale Order Desk.
    /// Fetches live catalog items &amp; stock levels from SilverCoreDB, validates cart
    /// checkout via pure ASP.NET CustomValidator, and commits orders in an ACID transaction.
    /// </summary>
    public partial class PlaceOrder : Page
    {
        public List<InventoryItemDto> ProductCatalog { get; private set; } = new List<InventoryItemDto>();
        public SpotRateDto SilverRate { get; private set; }
        public string CatalogJson { get; private set; } = "{}";
        public OrderDto PlacedOrder { get; private set; }
        public string OrderErrorMessage { get; private set; }

        protected HiddenField hfCartJson;
        protected Button btnConfirmPlaceOrder;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (Master is CustomerMaster master)
            {
                master.PageTitle = "Place an Order";
            }

            LoadCatalogAndRates();
        }

        private void LoadCatalogAndRates()
        {
            ProductCatalog = SilverCoreRepository.GetInventoryItems();
            var rates = SilverCoreRepository.GetSpotRates();
            SilverRate = rates.FirstOrDefault(r => r.Metal.Equals("SILVER", StringComparison.OrdinalIgnoreCase));

            var map = ProductCatalog.ToDictionary(
                p => p.ItemSku,
                p => new
                {
                    name = p.ItemName,
                    price = p.PricePerUnit,
                    maxStock = p.StockQuantity
                });

            CatalogJson = new JavaScriptSerializer().Serialize(map);
        }

        protected string GetCategoryIconEntity(string category)
        {
            switch (category)
            {
                case "Bullion": return "&#129352;";
                case "Jewelry": return "&#128141;";
                case "Utensils": return "&#127860;";
                case "Coins": return "&#129689;";
                case "Granules": return "&#10024;";
                default: return "&#128230;";
            }
        }

        /// <summary>
        /// Server-side CustomValidator confirming the cart is non-empty.
        /// </summary>
        protected void ValidateCartNotEmpty(object source, ServerValidateEventArgs args)
        {
            try
            {
                string json = (hfCartJson?.Value ?? string.Empty).Trim();
                if (string.IsNullOrEmpty(json))
                {
                    args.IsValid = false;
                    return;
                }
                var lines = new JavaScriptSerializer().Deserialize<List<OrderCartLineInput>>(json);
                args.IsValid = lines != null && lines.Any(l => l.Qty > 0);
            }
            catch
            {
                args.IsValid = false;
            }
        }

        protected void btnConfirmPlaceOrder_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid)
                return;

            try
            {
                int customerId = Session["CustomerId"] is int id ? id : 1;
                string json = (hfCartJson?.Value ?? "[]").Trim();
                var lines = new JavaScriptSerializer().Deserialize<List<OrderCartLineInput>>(json);

                PlacedOrder = SilverCoreRepository.PlaceCustomerOrder(customerId, lines);

                // Refresh catalog so displayed stock reflects the deduction immediately
                LoadCatalogAndRates();
                if (hfCartJson != null) hfCartJson.Value = string.Empty;
            }
            catch (Exception ex)
            {
                OrderErrorMessage = ex.Message;
            }
        }
    }
}
