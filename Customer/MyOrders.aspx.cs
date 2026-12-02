using System;
using System.Collections.Generic;
using System.Linq;
using System.Web.Script.Serialization;
using System.Web.UI;
using merchandise.Data;

namespace merchandise.Customer
{
    /// <summary>
    /// MyOrders: Code-behind class for the SilverCore Client Portal Order History view.
    /// Fetches the authenticated client's orders and itemized packing slips from SilverCoreDB.
    /// </summary>
    public partial class MyOrders : Page
    {
        public List<OrderDto> OrderList { get; private set; } = new List<OrderDto>();
        public int TotalOrders { get; private set; }
        public int DeliveredCount { get; private set; }
        public int CompletionRate { get; private set; }
        public int InTransitCount { get; private set; }
        public string UnpaidAmountCompact { get; private set; } = "0";
        public int UnpaidCount { get; private set; }
        public string OrdersJson { get; private set; } = "{}";

        protected void Page_Load(object sender, EventArgs e)
        {
            if (Master is CustomerMaster master)
            {
                master.PageTitle = "My Orders";
            }

            BindCustomerOrders();
        }

        private void BindCustomerOrders()
        {
            int customerId = Session["CustomerId"] is int id ? id : 1;
            OrderList = SilverCoreRepository.GetOrders(customerId);

            TotalOrders = OrderList.Count;
            DeliveredCount = OrderList.Count(o => o.FulfillmentStatus == "Delivered");
            CompletionRate = TotalOrders > 0 ? (int)Math.Round(DeliveredCount * 100.0 / TotalOrders) : 0;
            InTransitCount = OrderList.Count(o => o.FulfillmentStatus == "In Transit");

            var unpaidList = OrderList.Where(o => o.PaymentStatus != "Paid").ToList();
            UnpaidCount = unpaidList.Count;
            UnpaidAmountCompact = SilverCoreRepository.FormatInrCompact(unpaidList.Sum(o => o.TotalAmount));

            var map = OrderList.ToDictionary(
                o => o.OrderNumber,
                o => new
                {
                    orderNumber = o.OrderNumber,
                    orderDate = o.OrderDate.ToString("yyyy-MM-dd"),
                    estDelivery = o.EstDeliveryDate,
                    description = o.Description,
                    totalAmount = o.TotalAmount,
                    fulfillmentStatus = o.FulfillmentStatus,
                    paymentStatus = o.PaymentStatus,
                    dispatchSlip = o.DispatchSlip,
                    courier = o.CourierPartner,
                    items = o.Items.Select(x => new
                    {
                        name = x.ItemName,
                        purity = x.Purity,
                        qty = x.Quantity,
                        unitPrice = x.UnitPrice,
                        lineTotal = x.LineTotal
                    }).ToList()
                });

            OrdersJson = new JavaScriptSerializer().Serialize(map);
        }
    }
}
