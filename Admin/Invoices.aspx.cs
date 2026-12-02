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
    /// Invoices: Code-behind class for the Invoices &amp; Billing management view.
    /// Backed by SilverCoreDB (tbl_Invoices + tbl_InvoiceItems + tbl_Customers).
    /// Supports creating multi-item GST tax invoices using pure ASP.NET validation controls,
    /// previewing/printing tax invoices, and marking pending/overdue invoices as Paid.
    /// </summary>
    public partial class Invoices : Page
    {
        public List<InvoiceDto> InvoiceList { get; private set; } = new List<InvoiceDto>();
        public List<InventoryItemDto> CatalogItems { get; private set; } = new List<InventoryItemDto>();

        public decimal TotalPaidAmount { get; private set; }
        public int PaidCount { get; private set; }
        public decimal TotalPendingAmount { get; private set; }
        public int PendingCount { get; private set; }
        public decimal TotalOverdueAmount { get; private set; }
        public int OverdueCount { get; private set; }
        public string InvoicesJson { get; private set; } = "{}";

        // Create Invoice Modal ASP.NET Controls (ValidationGroup="CreateInvGroup")
        protected DropDownList ddlInvClient;
        protected TextBox txtInvDate;
        protected DropDownList ddlInvTerms;
        protected TextBox txtInvNotes;
        protected TextBox txtInvAssayCenter;
        protected TextBox txtInvArtisanRef;
        protected TextBox txtInvDispatchVault;
        protected HiddenField hfInvoiceLinesJson;
        protected Button btnCreateInvoice;

        // Preview Modal HiddenField & Mark Paid button
        protected HiddenField hfPreviewInvoiceNumber;
        protected Button btnMarkInvoicePaid;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (Master is AdminMaster master)
            {
                master.PageTitle = "Invoices";
                master.PageSubtitle = "Manage client billing, tax invoices, payment receipts, and GST ledgers";
            }

            BindInvoicesData();

            if (!IsPostBack)
            {
                PopulateClientDropdown();
                if (txtInvDate != null && string.IsNullOrEmpty(txtInvDate.Text))
                    txtInvDate.Text = DateTime.Today.ToString("yyyy-MM-dd");
            }
        }

        private void PopulateClientDropdown()
        {
            if (ddlInvClient == null) return;
            ddlInvClient.Items.Clear();
            ddlInvClient.Items.Add(new ListItem("Select client...", ""));
            foreach (var c in SilverCoreRepository.GetCustomers())
            {
                ddlInvClient.Items.Add(new ListItem($"{c.CompanyName} ({c.City}) - {c.CustomerCode}", c.CustomerId.ToString()));
            }
        }

        private void BindInvoicesData()
        {
            InvoiceList = SilverCoreRepository.GetInvoices();
            CatalogItems = SilverCoreRepository.GetInventoryItems();

            PaidCount = InvoiceList.Count(i => i.Status == "Paid");
            TotalPaidAmount = InvoiceList.Where(i => i.Status == "Paid").Sum(i => i.TotalAmount);

            PendingCount = InvoiceList.Count(i => i.Status == "Pending");
            TotalPendingAmount = InvoiceList.Where(i => i.Status == "Pending").Sum(i => i.TotalAmount);

            OverdueCount = InvoiceList.Count(i => i.Status == "Overdue");
            TotalOverdueAmount = InvoiceList.Where(i => i.Status == "Overdue").Sum(i => i.TotalAmount);

            var map = InvoiceList.ToDictionary(
                i => i.InvoiceNumber,
                i => new
                {
                    invoiceNumber = i.InvoiceNumber,
                    customerName = i.CustomerName,
                    customerCode = i.CustomerCode,
                    customerCity = i.CustomerCity,
                    invoiceDate = i.InvoiceDate.ToString("yyyy-MM-dd"),
                    dueDate = i.DueDate.ToString("yyyy-MM-dd"),
                    subTotal = i.SubTotal,
                    gstAmount = i.GstAmount,
                    totalAmount = i.TotalAmount,
                    status = i.Status,
                    paymentTerms = i.PaymentTerms,
                    assayCenter = i.AssayCenter,
                    artisanRef = i.ArtisanRef,
                    dispatchVault = i.DispatchVault,
                    notes = i.Notes,
                    items = i.Items.Select(x => new
                    {
                        description = x.ItemDescription,
                        qty = x.Quantity,
                        unitPrice = x.UnitPrice,
                        lineTotal = x.LineTotal
                    }).ToList()
                });

            InvoicesJson = new JavaScriptSerializer().Serialize(map);
        }

        /// <summary>
        /// Server-side CustomValidator handler confirming at least 1 valid invoice line item was selected.
        /// </summary>
        protected void ValidateInvoiceLines(object source, ServerValidateEventArgs args)
        {
            try
            {
                string json = (hfInvoiceLinesJson?.Value ?? string.Empty).Trim();
                if (string.IsNullOrEmpty(json))
                {
                    args.IsValid = false;
                    return;
                }
                var lines = new JavaScriptSerializer().Deserialize<List<InvoiceLineInput>>(json);
                args.IsValid = lines != null && lines.Any(l => l.Qty > 0 && l.UnitPrice > 0);
            }
            catch
            {
                args.IsValid = false;
            }
        }

        protected void btnCreateInvoice_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid)
                return;

            if (!int.TryParse(ddlInvClient?.SelectedValue, out int customerId))
                return;

            DateTime.TryParse(txtInvDate?.Text, out DateTime invDate);
            if (invDate == DateTime.MinValue) invDate = DateTime.Today;

            string json = (hfInvoiceLinesJson?.Value ?? "[]").Trim();
            var lines = new JavaScriptSerializer().Deserialize<List<InvoiceLineInput>>(json) ?? new List<InvoiceLineInput>();
            var validLines = lines.Where(l => l.Qty > 0 && l.UnitPrice > 0).ToList();
            if (validLines.Count == 0) return;

            SilverCoreRepository.CreateInvoice(
                customerId,
                invDate,
                ddlInvTerms?.SelectedValue ?? "Net 30",
                txtInvNotes?.Text?.Trim(),
                txtInvAssayCenter?.Text?.Trim(),
                txtInvArtisanRef?.Text?.Trim(),
                txtInvDispatchVault?.Text?.Trim(),
                validLines);

            Response.Redirect(Request.RawUrl, false);
            Context.ApplicationInstance.CompleteRequest();
        }

        protected void btnMarkInvoicePaid_Click(object sender, EventArgs e)
        {
            string invNum = (hfPreviewInvoiceNumber?.Value ?? string.Empty).Trim();
            if (!string.IsNullOrEmpty(invNum))
            {
                SilverCoreRepository.UpdateInvoiceStatus(invNum, "Paid");
            }

            Response.Redirect(Request.RawUrl, false);
            Context.ApplicationInstance.CompleteRequest();
        }
    }
}
