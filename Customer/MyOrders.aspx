<%@ Page Title="My Orders | SilverCore Customer Portal" Language="C#" MasterPageFile="~/Customer/CustomerMaster.Master" AutoEventWireup="true" CodeBehind="MyOrders.aspx.cs" Inherits="merchandise.Customer.MyOrders" %>
<%@ Import Namespace="merchandise.Data" %>

<asp:Content ID="HeadContentArea" ContentPlaceHolderID="HeadContent" runat="server">
    <style>
        .filter-controls-group { display: flex; align-items: center; gap: 12px; flex-wrap: wrap; }
        .order-meta-grid { display: grid; grid-template-columns: repeat(4, 1fr); gap: 12px; padding: 14px; background: #f8fafc; border: 1px solid var(--border); border-radius: var(--radius-sm); margin-bottom: 16px; }
        .order-meta-item label { display: block; font-size: 10.5px; font-weight: 700; text-transform: uppercase; color: var(--text-muted); margin-bottom: 3px; }
        .order-meta-item span { font-size: 13px; font-weight: 600; color: var(--text-primary); }
    </style>
</asp:Content>

<asp:Content ID="MainContentArea" ContentPlaceHolderID="MainContent" runat="server">

    <!-- STATS CARDS -->
    <div class="stats-row">
        <div class="stat-card blue">
            <div class="stat-label">Total Orders</div>
            <div class="stat-value blue"><%= TotalOrders %></div>
            <div class="stat-sub">Lifetime orders placed</div>
        </div>

        <div class="stat-card green">
            <div class="stat-label">Delivered</div>
            <div class="stat-value green"><%= DeliveredCount %></div>
            <div class="stat-sub"><%= CompletionRate %>% completion rate</div>
        </div>

        <div class="stat-card blue">
            <div class="stat-label">In Transit</div>
            <div class="stat-value blue"><%= InTransitCount %></div>
            <div class="stat-sub">Active logistics shipments</div>
        </div>

        <div class="stat-card red">
            <div class="stat-label">Unpaid Amount</div>
            <div class="stat-value <%= UnpaidCount > 0 ? "red" : "green" %>">&#8377;<%= UnpaidAmountCompact %></div>
            <div class="stat-sub"><%= UnpaidCount %> order<%= UnpaidCount == 1 ? "" : "s" %> pending payment</div>
        </div>
    </div>

    <!-- TABLE WRAPPER WITH SEARCH & MULTI-FILTER TOOLBAR -->
    <div class="data-table-wrap">
        <div class="table-toolbar">
            <div class="search-input-wrap" style="width: 320px;">
                <svg class="search-icon" width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                    <circle cx="11" cy="11" r="8"/><line x1="21" y1="21" x2="16.65" y2="16.65"/>
                </svg>
                <input type="text" id="orders-search" placeholder="Search orders by ID or item..." onkeyup="applyOrderFilters()" />
            </div>

            <div class="filter-controls-group">
                <select id="status-filter" class="form-control" style="width: 160px; font-size: 13px;" onchange="applyOrderFilters()">
                    <option value="all">All Fulfillment</option>
                    <option value="Delivered">Delivered</option>
                    <option value="In Transit">In Transit</option>
                    <option value="Pending">Pending</option>
                </select>

                <select id="payment-filter" class="form-control" style="width: 140px; font-size: 13px;" onchange="applyOrderFilters()">
                    <option value="all">All Payments</option>
                    <option value="Paid">Paid</option>
                    <option value="Unpaid">Unpaid</option>
                </select>

                <button type="button" class="btn btn-secondary btn-sm" onclick="resetOrderFilters()">Reset</button>
            </div>
        </div>

        <table class="data-table" id="orders-table">
            <thead>
                <tr>
                    <th style="width: 130px;">ORDER ID</th>
                    <th style="width: 120px;">DATE</th>
                    <th>DESCRIPTION</th>
                    <th style="width: 130px; text-align: right;">AMOUNT</th>
                    <th style="width: 120px; text-align: center;">STATUS</th>
                    <th style="width: 120px; text-align: center;">PAYMENT</th>
                </tr>
            </thead>
            <tbody>
                <% foreach (var o in OrderList) { %>
                <tr data-status="<%= Server.HtmlEncode(o.FulfillmentStatus) %>" data-payment="<%= Server.HtmlEncode(o.PaymentStatus) %>">
                    <td><span class="cell-link" onclick="viewOrderDetails('<%= Server.HtmlEncode(o.OrderNumber) %>')"><%= Server.HtmlEncode(o.OrderNumber) %></span></td>
                    <td class="text-secondary"><%= o.OrderDate.ToString("yyyy-MM-dd") %></td>
                    <td>
                        <div class="cell-primary"><%= Server.HtmlEncode(o.Description) %></div>
                        <div class="cell-secondary"><%= Server.HtmlEncode(o.CourierPartner) %> &middot; Dispatch Slip #<%= Server.HtmlEncode(o.DispatchSlip) %></div>
                    </td>
                    <td style="text-align: right;"><span class="cell-amount <%= o.PaymentStatus != "Paid" ? "red font-bold" : "" %>">&#8377;<%= SilverCoreRepository.FormatInr(o.TotalAmount) %></span></td>
                    <td style="text-align: center;"><span class="badge <%= o.FulfillmentBadgeClass %>"><%= Server.HtmlEncode(o.FulfillmentStatus) %></span></td>
                    <td style="text-align: center;"><span class="badge <%= o.PaymentBadgeClass %>"><%= Server.HtmlEncode(o.PaymentStatus) %></span></td>
                </tr>
                <% } %>
            </tbody>
        </table>

        <div class="table-footer" id="orders-table-footer">
            Showing <%= OrderList.Count %> of <%= OrderList.Count %> orders
        </div>
    </div>

    <!-- ORDER PACKING SLIP & RECEIPT MODAL -->
    <div class="modal fade" id="custOrderModal" tabindex="-1" aria-labelledby="custOrderModalLabel" aria-hidden="true">
        <div class="modal-dialog modal-lg modal-dialog-centered">
            <div class="modal-content">
                <div class="modal-header">
                    <div>
                        <h5 class="modal-title" id="custOrderModalLabel">
                            Order Packing Slip &mdash; <span id="co-num">ORD-8841</span>
                            <span id="co-fulfill-badge" class="badge badge-success" style="margin-left: 8px;">Delivered</span>
                            <span id="co-pay-badge" class="badge badge-success" style="margin-left: 4px;">Paid</span>
                        </h5>
                        <div class="cell-secondary">SilverCore Secured Bullion Dispatch Record</div>
                    </div>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>

                <div class="modal-body">
                    <div class="order-meta-grid">
                        <div class="order-meta-item"><label>ORDER DATE</label><span id="co-date">-</span></div>
                        <div class="order-meta-item"><label>EST. DELIVERY</label><span id="co-est">-</span></div>
                        <div class="order-meta-item"><label>DISPATCH SLIP</label><span id="co-slip">-</span></div>
                        <div class="order-meta-item"><label>COURIER</label><span id="co-courier">-</span></div>
                    </div>

                    <div class="data-table-wrap" style="border: 1px solid var(--border); margin-bottom: 14px;">
                        <table class="data-table" style="font-size: 13px;">
                            <thead>
                                <tr>
                                    <th>ITEM</th>
                                    <th>PURITY</th>
                                    <th style="text-align: right;">QTY</th>
                                    <th style="text-align: right;">UNIT PRICE</th>
                                    <th style="text-align: right;">LINE TOTAL</th>
                                </tr>
                            </thead>
                            <tbody id="co-items-tbody"></tbody>
                        </table>
                    </div>

                    <div class="invoice-totals">
                        <div class="totals-row total">
                            <span>Order Total:</span>
                            <span id="co-total">&#8377;0</span>
                        </div>
                    </div>
                </div>

                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" onclick="window.print()">Print Receipt</button>
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Close</button>
                </div>
            </div>
        </div>
    </div>

</asp:Content>

<asp:Content ID="ScriptsContentArea" ContentPlaceHolderID="ScriptsContent" runat="server">
    <script>
        const CUSTOMER_ORDERS_DATA = <%= OrdersJson %>;
        const TOTAL_CUST_ORDERS = <%= OrderList.Count %>;

        function applyOrderFilters() {
            const query = (document.getElementById('orders-search').value || '').toLowerCase().trim();
            const statusFilter = document.getElementById('status-filter').value;
            const paymentFilter = document.getElementById('payment-filter').value;
            const rows = document.querySelectorAll('#orders-table tbody tr');
            let visibleCount = 0;

            rows.forEach(function (row) {
                const rowText = row.textContent.toLowerCase();
                const rowStatus = row.getAttribute('data-status') || '';
                const rowPayment = row.getAttribute('data-payment') || '';
                const matchesQuery = query === '' || rowText.indexOf(query) !== -1;
                const matchesStatus = statusFilter === 'all' || rowStatus === statusFilter;
                const matchesPayment = paymentFilter === 'all' || rowPayment === paymentFilter;

                if (matchesQuery && matchesStatus && matchesPayment) {
                    row.style.display = '';
                    visibleCount++;
                } else {
                    row.style.display = 'none';
                }
            });

            const footerEl = document.getElementById('orders-table-footer');
            if (footerEl) footerEl.textContent = 'Showing ' + visibleCount + ' of ' + TOTAL_CUST_ORDERS + ' orders';
        }

        function resetOrderFilters() {
            document.getElementById('orders-search').value = '';
            document.getElementById('status-filter').value = 'all';
            document.getElementById('payment-filter').value = 'all';
            applyOrderFilters();
        }

        function viewOrderDetails(orderId) {
            const d = CUSTOMER_ORDERS_DATA[orderId];
            if (!d) return;

            document.getElementById('co-num').textContent = d.orderNumber;
            const fb = document.getElementById('co-fulfill-badge');
            fb.textContent = d.fulfillmentStatus;
            fb.className = 'badge ' + (d.fulfillmentStatus === 'Delivered' ? 'badge-success' : (d.fulfillmentStatus === 'In Transit' ? 'badge-info' : 'badge-warning'));

            const pb = document.getElementById('co-pay-badge');
            pb.textContent = d.paymentStatus;
            pb.className = 'badge ' + (d.paymentStatus === 'Paid' ? 'badge-success' : 'badge-danger');

            document.getElementById('co-date').textContent = d.orderDate;
            document.getElementById('co-est').textContent = d.estDelivery;
            document.getElementById('co-slip').textContent = d.dispatchSlip;
            document.getElementById('co-courier').textContent = d.courier;

            const tbody = document.getElementById('co-items-tbody');
            tbody.innerHTML = '';
            (d.items || []).forEach(function (itm) {
                const tr = document.createElement('tr');
                tr.innerHTML = `
                    <td class="cell-primary">${itm.name}</td>
                    <td><span class="badge badge-secondary" style="font-size:11px;">${itm.purity}</span></td>
                    <td style="text-align:right;">${itm.qty}</td>
                    <td style="text-align:right;">&#8377;${Math.round(itm.unitPrice).toLocaleString('en-IN')}</td>
                    <td style="text-align:right;font-weight:600;">&#8377;${Math.round(itm.lineTotal).toLocaleString('en-IN')}</td>
                `;
                tbody.appendChild(tr);
            });

            document.getElementById('co-total').innerHTML = '&#8377;' + Math.round(d.totalAmount).toLocaleString('en-IN');
            bootstrap.Modal.getOrCreateInstance(document.getElementById('custOrderModal')).show();
        }
    </script>
</asp:Content>
