using System;
using System.Collections.Generic;
using System.Globalization;
using System.Linq;
using System.Text.RegularExpressions;
using System.Web.Script.Serialization;
using System.Web.UI;
using System.Web.UI.WebControls;
using merchandise.Data;

namespace merchandise.Admin
{
    /// <summary>
    /// Code-behind class for the SilverCore Inventory Management Page.
    /// Loads SKU inventory &amp; workshop assay records from SilverCoreDB, calculates live
    /// KPI cards, and persists Add/Edit inventory updates using pure ASP.NET validation.
    /// </summary>
    public partial class Inventory : Page
    {
        public List<InventoryItemDto> InventoryList { get; private set; } = new List<InventoryItemDto>();
        public int TotalSkus { get; private set; }
        public int CategoryCount { get; private set; }
        public int InStockCount { get; private set; }
        public int LowStockCount { get; private set; }
        public int OutOfStockCount { get; private set; }
        public string TotalValueCompact { get; private set; }
        public string InventoryJson { get; private set; } = "{}";

        // Add Item Modal ASP.NET Controls (ValidationGroup="AddItemGroup")
        protected TextBox txtAddItemName;
        protected DropDownList ddlAddItemCat;
        protected DropDownList ddlAddItemPurity;
        protected TextBox txtAddItemWeight;
        protected DropDownList ddlAddItemStatus;
        protected TextBox txtAddItemQty;
        protected TextBox txtAddItemPrice;
        protected TextBox txtAddWsDate;
        protected TextBox txtAddWsProd;
        protected TextBox txtAddWsAapel;
        protected TextBox txtAddWsTuchWt;
        protected TextBox txtAddWsNetWt;
        protected TextBox txtAddWsTuch;
        protected TextBox txtAddWsFine;
        protected TextBox txtAddWsLabour;
        protected TextBox txtAddWsAavelFine;
        protected TextBox txtAddWsAavelLabour;
        protected TextBox txtAddWsRejection;
        protected Button btnAddItem;

        // Edit Item Modal ASP.NET Controls (ValidationGroup="EditItemGroup")
        protected HiddenField hfEditItemSku;
        protected TextBox txtEditItemName;
        protected DropDownList ddlEditItemCat;
        protected DropDownList ddlEditItemPurity;
        protected TextBox txtEditItemWeight;
        protected DropDownList ddlEditItemStatus;
        protected TextBox txtEditItemQty;
        protected TextBox txtEditItemPrice;
        protected TextBox txtEditWsDate;
        protected TextBox txtEditWsProd;
        protected TextBox txtEditWsAapel;
        protected TextBox txtEditWsTuchWt;
        protected TextBox txtEditWsNetWt;
        protected TextBox txtEditWsTuch;
        protected TextBox txtEditWsFine;
        protected TextBox txtEditWsLabour;
        protected TextBox txtEditWsAavelFine;
        protected TextBox txtEditWsAavelLabour;
        protected TextBox txtEditWsRejection;
        protected Button btnUpdateItem;

        protected void Page_Load(object sender, EventArgs e)
        {
            InitializePageTitleAndHeader();
            BindInventoryData();
        }

        private void InitializePageTitleAndHeader()
        {
            this.Title = "Inventory Management | SilverCore";

            if (Master.FindControl("PageTitleLiteral") is Literal litTitle)
                litTitle.Text = "Inventory Management";

            if (Master.FindControl("PageSubtitleLiteral") is Literal litSubtitle)
                litSubtitle.Text = "Track stock levels, purity, and supplier details across categories.";
        }

        private void BindInventoryData()
        {
            InventoryList = SilverCoreRepository.GetInventoryItems();
            TotalSkus = InventoryList.Count;
            CategoryCount = InventoryList.Select(i => i.CategoryName).Distinct().Count();
            InStockCount = InventoryList.Count(i => i.StockStatus == "In Stock");
            LowStockCount = InventoryList.Count(i => i.StockStatus == "Low Stock");
            OutOfStockCount = InventoryList.Count(i => i.StockStatus == "Out of Stock");
            TotalValueCompact = SilverCoreRepository.FormatInrCompact(InventoryList.Sum(i => i.TotalValue));

            var map = InventoryList.ToDictionary(
                i => i.ItemSku,
                i => new
                {
                    sku = i.ItemSku,
                    name = i.ItemName,
                    category = i.CategoryName,
                    purity = i.Purity,
                    weight = i.WeightDisplay,
                    status = i.StockStatus,
                    qty = i.StockQuantity,
                    price = i.PricePerUnit,
                    wsDate = i.WorkshopDate,
                    wsProd = string.IsNullOrEmpty(i.WorkshopProductName) ? i.ItemName : i.WorkshopProductName,
                    wsAapel = i.AapelWeightGrams?.ToString("0.00", CultureInfo.InvariantCulture) ?? "",
                    wsTuchWt = i.TuchWeightGrams?.ToString("0.00", CultureInfo.InvariantCulture) ?? "",
                    wsNetWt = i.NetWeightGrams?.ToString("0.00", CultureInfo.InvariantCulture) ?? "",
                    wsTuch = i.TuchPurityPercent?.ToString("0.00", CultureInfo.InvariantCulture) ?? "",
                    wsFine = i.FineMetalGrams?.ToString("0.00", CultureInfo.InvariantCulture) ?? "",
                    wsLabour = i.LabourCharges?.ToString("0.00", CultureInfo.InvariantCulture) ?? "",
                    wsAavelFine = i.AavelFineGrams?.ToString("0.00", CultureInfo.InvariantCulture) ?? "",
                    wsAavelLabour = i.AavelLabourCharges?.ToString("0.00", CultureInfo.InvariantCulture) ?? "",
                    wsRejection = i.RejectionDetails ?? ""
                });

            InventoryJson = new JavaScriptSerializer().Serialize(map);
        }

        /// <summary>
        /// Server-side handler for Add New Item modal (pure .NET validation via AddItemGroup).
        /// </summary>
        protected void btnAddItem_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid)
                return;

            string name = (txtAddItemName?.Text ?? string.Empty).Trim();
            string cat = ddlAddItemCat?.SelectedValue ?? "Bullion";
            string purity = ddlAddItemPurity?.SelectedValue ?? "999 Fine";
            string weightDisp = (txtAddItemWeight?.Text ?? "100g").Trim();
            string status = ddlAddItemStatus?.SelectedValue ?? "In Stock";

            int.TryParse(txtAddItemQty?.Text, out int qty);
            decimal.TryParse(txtAddItemPrice?.Text, NumberStyles.Any, CultureInfo.InvariantCulture, out decimal price);
            decimal weightGrams = ExtractNumericWeight(weightDisp);

            SilverCoreRepository.AddInventoryItem(
                name, cat, purity, weightDisp, weightGrams, qty, price, status,
                ParseNullableDate(txtAddWsDate?.Text),
                txtAddWsProd?.Text?.Trim(),
                ParseNullableDecimal(txtAddWsAapel?.Text),
                ParseNullableDecimal(txtAddWsTuchWt?.Text),
                ParseNullableDecimal(txtAddWsNetWt?.Text),
                ParseNullableDecimal(txtAddWsTuch?.Text),
                ParseNullableDecimal(txtAddWsFine?.Text),
                ParseNullableDecimal(txtAddWsLabour?.Text),
                ParseNullableDecimal(txtAddWsAavelFine?.Text),
                ParseNullableDecimal(txtAddWsAavelLabour?.Text),
                txtAddWsRejection?.Text?.Trim());

            Response.Redirect(Request.RawUrl, false);
            Context.ApplicationInstance.CompleteRequest();
        }

        /// <summary>
        /// Server-side handler for Edit Item modal (pure .NET validation via EditItemGroup).
        /// </summary>
        protected void btnUpdateItem_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid)
                return;

            string sku = (hfEditItemSku?.Value ?? string.Empty).Trim();
            if (string.IsNullOrEmpty(sku)) return;

            string name = (txtEditItemName?.Text ?? string.Empty).Trim();
            string cat = ddlEditItemCat?.SelectedValue ?? "Bullion";
            string purity = ddlEditItemPurity?.SelectedValue ?? "999 Fine";
            string weightDisp = (txtEditItemWeight?.Text ?? "100g").Trim();
            string status = ddlEditItemStatus?.SelectedValue ?? "In Stock";

            int.TryParse(txtEditItemQty?.Text, out int qty);
            decimal.TryParse(txtEditItemPrice?.Text, NumberStyles.Any, CultureInfo.InvariantCulture, out decimal price);

            SilverCoreRepository.UpdateInventoryItem(
                sku, name, cat, purity, weightDisp, qty, price, status,
                ParseNullableDate(txtEditWsDate?.Text),
                txtEditWsProd?.Text?.Trim(),
                ParseNullableDecimal(txtEditWsAapel?.Text),
                ParseNullableDecimal(txtEditWsTuchWt?.Text),
                ParseNullableDecimal(txtEditWsNetWt?.Text),
                ParseNullableDecimal(txtEditWsTuch?.Text),
                ParseNullableDecimal(txtEditWsFine?.Text),
                ParseNullableDecimal(txtEditWsLabour?.Text),
                ParseNullableDecimal(txtEditWsAavelFine?.Text),
                ParseNullableDecimal(txtEditWsAavelLabour?.Text),
                txtEditWsRejection?.Text?.Trim());

            Response.Redirect(Request.RawUrl, false);
            Context.ApplicationInstance.CompleteRequest();
        }

        protected string GetCategoryBadgeClass(string cat)
        {
            switch (cat)
            {
                case "Bullion":
                case "Granules": return "badge-purple";
                case "Jewelry": return "badge-info";
                case "Utensils": return "badge-orange";
                case "Coins": return "badge-teal";
                default: return "badge-secondary";
            }
        }

        protected string GetPurityBadgeClass(string purity)
        {
            if (purity.Contains("999")) return "badge-teal";
            if (purity.Contains("925")) return "badge-info";
            return "badge-muted";
        }

        protected string GetStockStatusBadgeClass(string status)
        {
            switch (status)
            {
                case "In Stock": return "badge-success";
                case "Low Stock": return "badge-warning";
                case "Out of Stock": return "badge-danger";
                default: return "badge-secondary";
            }
        }

        private static decimal ExtractNumericWeight(string display)
        {
            if (string.IsNullOrWhiteSpace(display)) return 100m;
            if (display.ToLowerInvariant().Contains("kg")) return 1000m;
            var match = Regex.Match(display, @"[\d.]+");
            if (match.Success && decimal.TryParse(match.Value, NumberStyles.Any, CultureInfo.InvariantCulture, out decimal val))
                return val;
            return 100m;
        }

        private static decimal? ParseNullableDecimal(string s)
        {
            if (decimal.TryParse((s ?? string.Empty).Trim(), NumberStyles.Any, CultureInfo.InvariantCulture, out decimal v))
                return v;
            return null;
        }

        private static DateTime? ParseNullableDate(string s)
        {
            if (DateTime.TryParse((s ?? string.Empty).Trim(), out DateTime d))
                return d;
            return null;
        }
    }
}
