using System;
using System.Linq;
using System.Web.UI;
using System.Web.UI.WebControls;
using merchandise.Data;

namespace merchandise.Customer
{
    /// <summary>
    /// MyAccount: Code-behind class for the SilverCore Client Portal Account &amp; Profile view.
    /// Fetches live customer profile &amp; summary metrics from SilverCoreDB and persists
    /// profile updates via pure ASP.NET validation controls.
    /// </summary>
    public partial class MyAccount : Page
    {
        public CustomerDto CustomerProfile { get; private set; }
        public string TotalPurchasesCompact { get; private set; } = "0";
        public string TotalVolumeText { get; private set; } = "0.0 kg";
        public string OutstandingCompact { get; private set; } = "0";
        public int OrdersPlaced { get; private set; }
        public int OrdersDelivered { get; private set; }
        public string MemberSince { get; private set; } = "Jan 2024";

        // Edit Profile Modal Controls (ValidationGroup="EditProfileGroup")
        protected TextBox txtProfileName;
        protected TextBox txtProfileEmail;
        protected TextBox txtProfilePhone;
        protected TextBox txtProfileCity;
        protected TextBox txtProfileAddress;
        protected Button btnSaveProfile;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (Master is CustomerMaster master)
            {
                master.PageTitle = "My Account";
            }

            LoadCustomerAccount();

            if (!IsPostBack && CustomerProfile != null)
            {
                if (txtProfileName != null) txtProfileName.Text = CustomerProfile.ContactPerson;
                if (txtProfileEmail != null) txtProfileEmail.Text = CustomerProfile.Email;
                if (txtProfilePhone != null) txtProfilePhone.Text = CustomerProfile.Phone;
                if (txtProfileCity != null) txtProfileCity.Text = CustomerProfile.City;
                if (txtProfileAddress != null) txtProfileAddress.Text = CustomerProfile.Address;
            }
        }

        private void LoadCustomerAccount()
        {
            int customerId = Session["CustomerId"] is int id ? id : 1;
            CustomerProfile = SilverCoreRepository.GetCustomerById(customerId);
            if (CustomerProfile == null)
            {
                CustomerProfile = SilverCoreRepository.GetCustomers().FirstOrDefault() ?? new CustomerDto
                {
                    CustomerId = 1,
                    CustomerCode = "C-1021",
                    CompanyName = "Priya Ornaments Pvt Ltd",
                    ContactPerson = "Priya Mehta",
                    Email = "priya@priyaornaments.com",
                    Phone = "+91 98200 11234",
                    City = "Mumbai",
                    Address = "Unit 402, Zaveri Bazaar Bullion House, Mumbai"
                };
            }

            var orders = SilverCoreRepository.GetOrders(CustomerProfile.CustomerId);
            OrdersPlaced = orders.Count;
            OrdersDelivered = orders.Count(o => o.FulfillmentStatus == "Delivered");
            TotalPurchasesCompact = SilverCoreRepository.FormatInrCompact(orders.Sum(o => o.TotalAmount));
            TotalVolumeText = CustomerProfile.TotalVolumeKg.ToString("0.0") + " kg";
            OutstandingCompact = SilverCoreRepository.FormatInrCompact(CustomerProfile.OutstandingBalance);
            MemberSince = CustomerProfile.CreatedAt != DateTime.MinValue ? CustomerProfile.CreatedAt.ToString("MMM yyyy") : "Jan 2024";
        }

        protected void btnSaveProfile_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid)
                return;

            int customerId = Session["CustomerId"] is int id ? id : 1;
            string newName = (txtProfileName?.Text ?? string.Empty).Trim();
            string newEmail = (txtProfileEmail?.Text ?? string.Empty).Trim();
            string newPhone = (txtProfilePhone?.Text ?? string.Empty).Trim();
            string newCity = (txtProfileCity?.Text ?? string.Empty).Trim();
            string newAddress = (txtProfileAddress?.Text ?? string.Empty).Trim();

            SilverCoreRepository.UpdateCustomerProfile(customerId, newName, newEmail, newPhone, newCity, newAddress);

            // Sync active session identity so sidebar reflects updated name immediately
            Session["UserName"] = newName;
            var parts = newName.Split(new[] { ' ' }, StringSplitOptions.RemoveEmptyEntries);
            Session["UserAvatar"] = parts.Length >= 2
                ? (parts[0].Substring(0, 1) + parts[parts.Length - 1].Substring(0, 1)).ToUpper()
                : (newName.Length > 0 ? newName.Substring(0, 1).ToUpper() : "PM");

            Response.Redirect(Request.RawUrl, false);
            Context.ApplicationInstance.CompleteRequest();
        }
    }
}
