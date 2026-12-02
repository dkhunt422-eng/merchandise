using System;
using System.Collections.Generic;
using System.Linq;
using System.Web.UI;
using merchandise.Data;

namespace merchandise.Customer
{
    /// <summary>
    /// Dashboard: Code-behind class for the SilverCore Client Portal Dashboard view.
    /// Dynamically loads the authenticated customer's profile, KPI totals, recent
    /// orders, and outstanding balance alert directly from SilverCoreDB.
    /// </summary>
    public partial class Dashboard : Page
    {
        public string ClientFirstName { get; private set; } = "Priya";
        public string CompanyName { get; private set; } = "Priya Ornaments Pvt Ltd";
        public string City { get; private set; } = "Mumbai";

        public int TotalOrders { get; private set; }
        public int DeliveredOrders { get; private set; }
        public int InTransitOrders { get; private set; }
        public string TotalSpendCompact { get; private set; } = "0";
        public decimal OutstandingAmount { get; private set; }
        public string OutstandingCompact { get; private set; } = "0";

        public List<OrderDto> RecentOrders { get; private set; } = new List<OrderDto>();

        protected void Page_Load(object sender, EventArgs e)
        {
            if (Master is CustomerMaster master)
            {
                master.PageTitle = "My Dashboard";
            }

            LoadCustomerDashboard();
        }

        private void LoadCustomerDashboard()
        {
            int customerId = Session["CustomerId"] is int id ? id : 1;
            var cust = SilverCoreRepository.GetCustomerById(customerId);
            if (cust != null)
            {
                ClientFirstName = (cust.ContactPerson ?? "Client").Split(' ')[0];
                CompanyName = cust.CompanyName;
                City = cust.City;
                OutstandingAmount = cust.OutstandingBalance;
                OutstandingCompact = SilverCoreRepository.FormatInrCompact(cust.OutstandingBalance);
            }

            var orders = SilverCoreRepository.GetOrders(customerId);
            TotalOrders = orders.Count;
            DeliveredOrders = orders.Count(o => o.FulfillmentStatus == "Delivered");
            InTransitOrders = orders.Count(o => o.FulfillmentStatus == "In Transit");
            TotalSpendCompact = SilverCoreRepository.FormatInrCompact(orders.Sum(o => o.TotalAmount));
            RecentOrders = orders.Take(5).ToList();
        }
    }
}
