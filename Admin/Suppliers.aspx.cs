using System;
using System.Collections.Generic;
using System.Globalization;
using System.Linq;
using System.Web.Script.Serialization;
using System.Web.UI;
using System.Web.UI.WebControls;
using merchandise.Data;

namespace merchandise.Admin
{
    /// <summary>
    /// Suppliers: Code-behind class for the SilverCore Supplier &amp; Refinery Management module.
    /// Backed by SilverCoreDB (tbl_Suppliers) with full Add &amp; Edit persistence and pure .NET validation.
    /// </summary>
    public partial class Suppliers : Page
    {
        public List<SupplierDto> SupplierLedger { get; private set; } = new List<SupplierDto>();
        public int TotalSuppliers { get; private set; }
        public int ActiveSuppliers { get; private set; }
        public int UpcomingDeliveriesCount { get; private set; }
        public decimal AverageAssayedPurity { get; private set; }
        public string SuppliersJson { get; private set; } = "{}";

        // Add Supplier Modal Controls (ValidationGroup="AddSupGroup")
        protected TextBox txtAddSupplierName;
        protected TextBox txtAddSupplierLocation;
        protected TextBox txtAddSupplierContact;
        protected TextBox txtAddSupplierPhone;
        protected DropDownList ddlAddSupTerms;
        protected TextBox txtAddSupplierPurity;
        protected TextBox txtAddSupNextDelivery;
        protected DropDownList ddlAddSupStatus;
        protected TextBox txtAddSupRating;
        protected TextBox txtAddSupFacility;
        protected TextBox txtAddSupInspector;
        protected TextBox txtAddSupCapacity;
        protected TextBox txtAddSupNotes;
        protected Button btnAddSupplier;

        // Edit Supplier Modal Controls (ValidationGroup="EditSupGroup")
        protected HiddenField hfEditSupplierCode;
        protected TextBox txtEditSupName;
        protected TextBox txtEditSupLocation;
        protected TextBox txtEditSupContact;
        protected TextBox txtEditSupPhone;
        protected DropDownList ddlEditSupTerms;
        protected TextBox txtEditSupPurity;
        protected TextBox txtEditSupNextDelivery;
        protected DropDownList ddlEditSupStatus;
        protected TextBox txtEditSupRating;
        protected TextBox txtEditSupFacility;
        protected TextBox txtEditSupInspector;
        protected TextBox txtEditSupCapacity;
        protected TextBox txtEditSupNotes;
        protected Button btnUpdateSupplier;

        protected void Page_Load(object sender, EventArgs e)
        {
            ConfigureMasterPageChrome();
            BindSupplierData();
        }

        private void ConfigureMasterPageChrome()
        {
            if (Master is AdminMaster adminMaster)
            {
                adminMaster.PageTitle = "Supplier Management";
                adminMaster.PageSubtitle = "Coordinate precious metal supply lines, assay quality compliance, payment terms, and delivery schedules.";
            }
        }

        private void BindSupplierData()
        {
            SupplierLedger = SilverCoreRepository.GetSuppliers();
            TotalSuppliers = SupplierLedger.Count;
            ActiveSuppliers = SupplierLedger.Count(s => s.Status == "Active");
            UpcomingDeliveriesCount = SupplierLedger.Count(s => s.NextDeliveryDate.HasValue && s.Status == "Active");
            AverageAssayedPurity = SupplierLedger.Count > 0 ? Math.Round(SupplierLedger.Average(s => s.AvgPurityPercentage), 2) : 0m;

            var map = SupplierLedger.ToDictionary(
                s => s.SupplierCode,
                s => new
                {
                    code = s.SupplierCode,
                    name = s.SupplierName,
                    location = s.Location,
                    contact = s.ContactPerson,
                    phone = s.Phone,
                    terms = s.PaymentTerms,
                    purity = s.AvgPurityPercentage.ToString("0.00", CultureInfo.InvariantCulture),
                    nextDelivery = s.NextDeliveryDate.HasValue ? s.NextDeliveryDate.Value.ToString("yyyy-MM-dd") : "",
                    status = s.Status,
                    rating = s.Rating.ToString("0.0", CultureInfo.InvariantCulture),
                    facility = s.RefineryFacility,
                    inspector = s.QaAssayer,
                    capacity = s.MonthlyCapacityKg,
                    notes = s.Notes
                });

            SuppliersJson = new JavaScriptSerializer().Serialize(map);
        }

        protected string RenderStarsHtml(decimal rating)
        {
            int filled = (int)Math.Round(rating, MidpointRounding.AwayFromZero);
            if (filled < 0) filled = 0;
            if (filled > 5) filled = 5;
            string stars = new string('★', filled).Replace("★", "&#9733;");
            string empty = new string('☆', 5 - filled).Replace("☆", "&#9733;");
            return empty.Length > 0
                ? $"<span class=\"stars\">{stars}<span class=\"star-empty\">{empty}</span></span>"
                : $"<span class=\"stars\">{stars}</span>";
        }

        protected void btnAddSupplier_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid)
                return;

            string name = (txtAddSupplierName?.Text ?? string.Empty).Trim();
            string location = (txtAddSupplierLocation?.Text ?? string.Empty).Trim();
            string contact = (txtAddSupplierContact?.Text ?? string.Empty).Trim();
            string phone = (txtAddSupplierPhone?.Text ?? string.Empty).Trim();
            string terms = ddlAddSupTerms?.SelectedValue ?? "Net 30";
            decimal.TryParse(txtAddSupplierPurity?.Text, NumberStyles.Any, CultureInfo.InvariantCulture, out decimal purity);
            DateTime? nextDel = DateTime.TryParse(txtAddSupNextDelivery?.Text, out DateTime nd) ? nd : (DateTime?)null;
            string status = ddlAddSupStatus?.SelectedValue ?? "Active";
            decimal.TryParse(txtAddSupRating?.Text, NumberStyles.Any, CultureInfo.InvariantCulture, out decimal rating);
            int.TryParse(txtAddSupCapacity?.Text, out int cap);

            SilverCoreRepository.AddSupplier(
                name, location, contact, phone, terms, purity, nextDel, status, rating,
                txtAddSupFacility?.Text?.Trim(),
                txtAddSupInspector?.Text?.Trim(),
                cap,
                txtAddSupNotes?.Text?.Trim());

            Response.Redirect(Request.RawUrl, false);
            Context.ApplicationInstance.CompleteRequest();
        }

        protected void btnUpdateSupplier_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid)
                return;

            string code = (hfEditSupplierCode?.Value ?? string.Empty).Trim();
            if (string.IsNullOrEmpty(code)) return;

            string name = (txtEditSupName?.Text ?? string.Empty).Trim();
            string location = (txtEditSupLocation?.Text ?? string.Empty).Trim();
            string contact = (txtEditSupContact?.Text ?? string.Empty).Trim();
            string phone = (txtEditSupPhone?.Text ?? string.Empty).Trim();
            string terms = ddlEditSupTerms?.SelectedValue ?? "Net 30";
            decimal.TryParse(txtEditSupPurity?.Text, NumberStyles.Any, CultureInfo.InvariantCulture, out decimal purity);
            DateTime? nextDel = DateTime.TryParse(txtEditSupNextDelivery?.Text, out DateTime nd) ? nd : (DateTime?)null;
            string status = ddlEditSupStatus?.SelectedValue ?? "Active";
            decimal.TryParse(txtEditSupRating?.Text, NumberStyles.Any, CultureInfo.InvariantCulture, out decimal rating);
            int.TryParse(txtEditSupCapacity?.Text, out int cap);

            SilverCoreRepository.UpdateSupplier(
                code, name, location, contact, phone, terms, purity, nextDel, status, rating,
                txtEditSupFacility?.Text?.Trim(),
                txtEditSupInspector?.Text?.Trim(),
                cap,
                txtEditSupNotes?.Text?.Trim());

            Response.Redirect(Request.RawUrl, false);
            Context.ApplicationInstance.CompleteRequest();
        }
    }
}
