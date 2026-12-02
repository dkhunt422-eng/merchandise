using System;
using System.Collections.Generic;
using System.Linq;
using System.Web.Script.Serialization;
using System.Web.UI;
using System.Web.UI.WebControls;
using merchandise.Data;

namespace merchandise.Admin
{
    /// <summary>
    /// Orders: Code-behind class for the SilverCore Orders & Logistics Management view.
    /// Loads commercial orders & itemized packing slips from SilverCoreDB, supports
    /// deep-linking (?id=ORD-xxxx, ?status=..., ?q=...), and persists status updates.
    /// </summary>
    public partial class Orders : Page
    {
        public List<OrderDto> OrderList { get; private set; } = new List<OrderDto>();
        public string InitialStatusFilter { get; private set; }
        public string InitialSearchQuery { get; private set; }
        public string TargetOrderId { get; private set; }
        public string OrdersJson { get; private set; } = "{}";

        protected HiddenField hfSelectedOrder;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (Master is AdminMaster master)
            {
                master.PageTitle = "Orders Management";
                master.PageSubtitle = "Track commercial bullion dispatches, client orders, and logistics fulfillment";
            }

            BindOrders();

            string reqId = Request.QueryString["id"];
            if (!string.IsNullOrEmpty(reqId))
            {
                TargetOrderId = reqId.Trim();
            }

            string reqStatus = Request.QueryString["status"];
            if (!string.IsNullOrEmpty(reqStatus))
            {
                InitialStatusFilter = reqStatus.Trim();
            }

            string reqQuery = Request.QueryString["q"];
            if (!string.IsNullOrEmpty(reqQuery))
            {
                InitialSearchQuery = reqQuery.Trim();
            }
        }

        private void BindOrders()
        {
            OrderList = SilverCoreRepository.GetOrders();

            var map = OrderList.ToDictionary(
                o => o.OrderNumber,
                o => new
                {
                    orderNumber = o.OrderNumber,
                    customerName = o.CustomerName,
                    customerCity = o.CustomerCity,
                    customerLiaison = o.CustomerLiaison,
                    customerPhone = o.CustomerPhone,
                    customerEmail = o.CustomerEmail,
                    orderDate = o.OrderDate.ToString("dd-MMM-yyyy"),
                    estDeliveryDate = o.EstDeliveryDate,
                    description = o.Description,
                    totalAmount = o.TotalAmount,
                    fulfillmentStatus = o.FulfillmentStatus,
                    paymentStatus = o.PaymentStatus,
                    dispatchSlip = o.DispatchSlip,
                    courierPartner = o.CourierPartner,
                    items = o.Items.Select(itm => new
                    {
                        name = itm.ItemName,
                        category = itm.Category,
                        purity = itm.Purity,
                        qty = itm.Quantity,
                        unitPrice = itm.UnitPrice,
                        lineTotal = itm.LineTotal
                    }).ToList()
                });

            OrdersJson = new JavaScriptSerializer().Serialize(map);
        }

        protected void btnMarkInTransit_Click(object sender, EventArgs e)
        {
            UpdateActiveOrder("In Transit", null);
        }

        protected void btnMarkDelivered_Click(object sender, EventArgs e)
        {
            UpdateActiveOrder("Delivered", null);
        }

        protected void btnMarkPaid_Click(object sender, EventArgs e)
        {
            UpdateActiveOrder(null, "Paid");
        }

        private void UpdateActiveOrder(string fulfillmentStatus, string paymentStatus)
        {
            string orderNum = (hfSelectedOrder?.Value ?? string.Empty).Trim();
            if (!string.IsNullOrEmpty(orderNum))
            {
                SilverCoreRepository.UpdateOrderStatus(orderNum, fulfillmentStatus, paymentStatus);
            }

            Response.Redirect("~/Admin/Orders.aspx?id=" + Server.UrlEncode(orderNum), false);
            Context.ApplicationInstance.CompleteRequest();
        }
    }
}
