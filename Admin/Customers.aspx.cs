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
    /// Customers: Code-behind class for the SilverCore Customer Management page.
    /// Backed by SilverCoreDB (tbl_Customers + tbl_Orders).
    /// Supports dynamic KPIs, real customer detail inspection with per-client order history,
    /// and pure ASP.NET validated Add &amp; Edit Customer workflows.
    /// </summary>
    public partial class Customers : Page
    {
        public List<CustomerDto> CustomerList { get; private set; } = new List<CustomerDto>();
        public int TotalClients { get; private set; }
        public int ClientsWithBalance { get; private set; }
        public string TotalOutstandingCompact { get; private set; }
        public decimal TotalVolumeKg { get; private set; }
        public string CustomersJson { get; private set; } = "{}";

        protected HiddenField hfCustomersJson;

        // Add Customer Modal Controls (ValidationGroup="AddCustGroup")
        protected TextBox txtAddCustCompany;
        protected TextBox txtAddCustContact;
        protected TextBox txtAddCustCity;
        protected TextBox txtAddCustPhone;
        protected TextBox txtAddCustEmail;
        protected TextBox txtAddCustOutstanding;
        protected TextBox txtAddCustVolume;
        protected DropDownList ddlAddCustWorkshop;
        protected TextBox txtAddCustSupervisor;
        protected Button btnAddCust;

        // Edit Customer Modal Controls (ValidationGroup="EditCustGroup")
        protected HiddenField hfEditCustCode;
        protected TextBox txtEditCustCompany;
        protected TextBox txtEditCustContact;
        protected TextBox txtEditCustCity;
        protected TextBox txtEditCustPhone;
        protected TextBox txtEditCustEmail;
        protected TextBox txtEditCustOutstanding;
        protected DropDownList ddlEditCustWorkshop;
        protected TextBox txtEditCustSupervisor;
        protected Button btnUpdateCust;

        protected void Page_Load(object sender, EventArgs e)
        {
            ConfigureMasterPageChrome();
            BindCustomerData();
        }

        private void ConfigureMasterPageChrome()
        {
            if (Master is AdminMaster adminMaster)
            {
                adminMaster.PageTitle = "Customer Management";
                adminMaster.PageSubtitle = "Oversee institutional bullion accounts, credit limits, physical delivery volumes, and historical ledgers.";
            }
        }

        private void BindCustomerData()
        {
            CustomerList = SilverCoreRepository.GetCustomers();
            var allOrders = SilverCoreRepository.GetOrders();

            TotalClients = CustomerList.Count;
            ClientsWithBalance = CustomerList.Count(c => c.OutstandingBalance > 0);
            TotalOutstandingCompact = SilverCoreRepository.FormatInrCompact(CustomerList.Sum(c => c.OutstandingBalance));
            TotalVolumeKg = CustomerList.Sum(c => c.TotalVolumeKg);

            var map = CustomerList.ToDictionary(
                c => c.CustomerCode,
                c =>
                {
                    var custOrders = allOrders
                        .Where(o => o.CustomerId == c.CustomerId)
                        .OrderByDescending(o => o.OrderDate)
                        .Select(o => new
                        {
                            orderNumber = o.OrderNumber,
                            orderDate = o.OrderDate.ToString("yyyy-MM-dd"),
                            description = o.Description,
                            totalAmount = o.TotalAmount,
                            fulfillmentStatus = o.FulfillmentStatus,
                            paymentStatus = o.PaymentStatus
                        }).ToList();

                    return new
                    {
                        code = c.CustomerCode,
                        company = c.CompanyName,
                        initial = c.AvatarInitial,
                        colorClass = c.AvatarColorClass,
                        contact = c.ContactPerson,
                        city = c.City,
                        phone = c.Phone,
                        email = c.Email,
                        volumeKg = c.TotalVolumeKg,
                        outstanding = c.OutstandingBalance,
                        workshop = c.AssignedWorkshop,
                        supervisor = c.WorkshopSupervisor,
                        orders = custOrders
                    };
                });

            CustomersJson = new JavaScriptSerializer().Serialize(map);
            if (hfCustomersJson != null)
            {
                hfCustomersJson.Value = CustomersJson;
            }
        }

        protected void btnAddCust_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid)
                return;

            string companyName = (txtAddCustCompany?.Text ?? string.Empty).Trim();
            string contactPerson = (txtAddCustContact?.Text ?? string.Empty).Trim();
            string city = (txtAddCustCity?.Text ?? string.Empty).Trim();
            string phone = (txtAddCustPhone?.Text ?? string.Empty).Trim();
            string email = (txtAddCustEmail?.Text ?? string.Empty).Trim();
            decimal.TryParse(txtAddCustVolume?.Text, NumberStyles.Any, CultureInfo.InvariantCulture, out decimal vol);
            decimal.TryParse(txtAddCustOutstanding?.Text, NumberStyles.Any, CultureInfo.InvariantCulture, out decimal bal);
            string workshop = ddlAddCustWorkshop?.SelectedValue ?? "Zaveri Hall 1";
            string supervisor = (txtAddCustSupervisor?.Text ?? string.Empty).Trim();

            SilverCoreRepository.AddCustomer(companyName, contactPerson, city, phone, email, vol, bal, workshop, supervisor);

            Response.Redirect(Request.RawUrl, false);
            Context.ApplicationInstance.CompleteRequest();
        }

        protected void btnUpdateCust_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid)
                return;

            string code = (hfEditCustCode?.Value ?? string.Empty).Trim();
            if (string.IsNullOrEmpty(code)) return;

            string companyName = (txtEditCustCompany?.Text ?? string.Empty).Trim();
            string contactPerson = (txtEditCustContact?.Text ?? string.Empty).Trim();
            string city = (txtEditCustCity?.Text ?? string.Empty).Trim();
            string phone = (txtEditCustPhone?.Text ?? string.Empty).Trim();
            string email = (txtEditCustEmail?.Text ?? string.Empty).Trim();
            decimal.TryParse(txtEditCustOutstanding?.Text, NumberStyles.Any, CultureInfo.InvariantCulture, out decimal bal);
            string workshop = ddlEditCustWorkshop?.SelectedValue ?? "Zaveri Hall 1";
            string supervisor = (txtEditCustSupervisor?.Text ?? string.Empty).Trim();

            SilverCoreRepository.UpdateCustomerByCode(code, companyName, contactPerson, city, phone, email, bal, workshop, supervisor);

            Response.Redirect(Request.RawUrl, false);
            Context.ApplicationInstance.CompleteRequest();
        }
    }
}
