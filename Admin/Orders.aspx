<%@ Page Title="Orders & Logistics | SilverCore" Language="C#" MasterPageFile="~/Admin/AdminMaster.Master" AutoEventWireup="true" CodeBehind="Orders.aspx.cs" Inherits="merchandise.Admin.Orders" %>

<%-- 
    ========================================================================
    SILVERCORE MERCHANT ADMINISTRATION PLATFORM - ORDERS & LOGISTICS
    ========================================================================
    File: Admin/Orders.aspx
    Purpose: Provides the enterprise order management and fulfillment audit ledger.
             Enables wholesale merchants to monitor procurement dispatches, audit
             carrier tracking slips, inspect itemized bullion orders, and update
             fulfillment statuses.
    Key Capabilities:
      - Deep-linking support via query string ?id=ORD-xxxx to automatically trigger
        the comprehensive Order Details Modal for immediate inspection.
      - Real-time client-side multi-criteria filtering by text, fulfillment, and payment.
      - Itemized line items breakdown with purity grades and GST calculation.
    ========================================================================
--%>

<asp:Content ID="HeadContentArea" ContentPlaceHolderID="HeadContent" runat="server">
    <style>
        .order-meta-grid {
            display: grid;
            grid-template-columns: repeat(4, 1fr);
            gap: 14px;
            margin-bottom: 20px;
            padding: 16px;
            background: #f8fafc;
            border: 1px solid var(--border);
            border-radius: var(--radius-sm);
        }

        .order-meta-item label {
            display: block;
            font-size: 10.5px;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 0.5px;
            color: var(--text-muted);
            margin-bottom: 4px;
        }

        .order-meta-item span {
            font-size: 13.5px;
            font-weight: 600;
            color: var(--text-primary);
        }

        /* Logistics Timeline Tracker */
        .logistics-timeline {
            display: flex;
            align-items: center;
            justify-content: space-between;
            position: relative;
            margin: 24px 8px 24px;
            padding: 0;
        }

        .logistics-timeline::before {
            content: '';
            position: absolute;
            top: 14px;
            left: 20px;
            right: 20px;
            height: 3px;
            background: var(--border);
            z-index: 1;
        }

        .timeline-step {
            display: flex;
            flex-direction: column;
            align-items: center;
            position: relative;
            z-index: 2;
        }

        .timeline-icon {
            width: 32px;
            height: 32px;
            border-radius: 50%;
            background: #fff;
            border: 2px solid var(--border);
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 12px;
            font-weight: 700;
            color: var(--text-muted);
            transition: all var(--transition);
        }

        .timeline-step.completed .timeline-icon {
            background: var(--success);
            border-color: var(--success);
            color: #fff;
        }

        .timeline-step.active .timeline-icon {
            background: var(--primary);
            border-color: var(--primary);
            color: #fff;
            box-shadow: 0 0 0 4px var(--primary-light);
        }

        .timeline-label {
            font-size: 11px;
            font-weight: 600;
            color: var(--text-secondary);
            margin-top: 6px;
            text-align: center;
        }

        .timeline-step.active .timeline-label,
        .timeline-step.completed .timeline-label {
            color: var(--text-primary);
            font-weight: 700;
        }
    </style>
</asp:Content>

<asp:Content ID="MainContentArea" ContentPlaceHolderID="MainContent" runat="server">

    <%-- ==================================================================== --%>
    <%-- SECTION 1: ORDERS SUMMARY STAT CARDS                                 --%>
    <%-- ==================================================================== --%>
    <div class="stats-row" aria-label="Orders Key Performance Indicators">
        <!-- Stat Card 1: Total Orders (Blue Accent) -->
        <div class="stat-card blue">
            <div class="stat-icon" style="background: var(--primary-light); color: var(--primary);">
                &#128230;
            </div>
            <div class="stat-label">Total Orders</div>
            <div class="stat-value blue"><%= OrderList.Count %></div>
            <div class="stat-sub">Lifetime commercial order book</div>
        </div>

        <!-- Stat Card 2: In Transit (Info Accent) -->
        <div class="stat-card blue">
            <div class="stat-icon" style="background: var(--info-bg); color: var(--info);">
                &#128666;
            </div>
            <div class="stat-label">In Transit</div>
            <div class="stat-value blue"><%= OrderList.Count(o => o.FulfillmentStatus == "In Transit") %></div>
            <div class="stat-sub">Active secured vault dispatches</div>
        </div>

        <!-- Stat Card 3: Pending Orders (Warning Accent) -->
        <div class="stat-card orange">
            <div class="stat-icon" style="background: var(--warning-bg); color: var(--warning);">
                &#9203;
            </div>
            <div class="stat-label">Pending Dispatch</div>
            <div class="stat-value orange"><%= OrderList.Count(o => o.FulfillmentStatus == "Pending") %></div>
            <div class="stat-sub">Awaiting warehouse bay clearance</div>
        </div>

        <!-- Stat Card 4: Total Order Value (Purple Accent) -->
        <div class="stat-card purple">
            <div class="stat-icon" style="background: var(--purple-bg); color: var(--purple);">
                &#8377;
            </div>
            <div class="stat-label">Total Book Value</div>
            <div class="stat-value purple">&#8377;<%= OrderList.Sum(o => o.TotalAmount).ToString("N0") %></div>
            <div class="stat-sub">Cumulative gross merchandise sales</div>
        </div>
    </div>

    <%-- ==================================================================== --%>
    <%-- SECTION 2: TOOLBAR CONTROLS & FILTERS                                --%>
    <%-- ==================================================================== --%>
    <div class="data-table-wrap">
        
        <div class="table-toolbar">
            <!-- Left: Search Box -->
            <div class="search-input-wrap" style="width: 350px;">
                <svg class="search-icon" width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                    <circle cx="11" cy="11" r="8"/><line x1="21" y1="21" x2="16.65" y2="16.65"/>
                </svg>
                <input type="text" id="order-search-input" placeholder="Search by Order ID, client, city, or items..." onkeyup="filterOrdersTable()" />
            </div>

            <!-- Right: Filter Dropdowns -->
            <div style="display: flex; gap: 10px; align-items: center; flex-wrap: wrap;">
                <!-- Fulfillment Filter -->
                <select id="fulfillment-filter" class="form-control" style="width: 160px; font-size: 13px;" onchange="filterOrdersTable()">
                    <option value="all">All Fulfillment</option>
                    <option value="Delivered">Delivered</option>
                    <option value="In Transit">In Transit</option>
                    <option value="Pending">Pending</option>
                </select>

                <!-- Payment Status Filter -->
                <select id="payment-status-filter" class="form-control" style="width: 140px; font-size: 13px;" onchange="filterOrdersTable()">
                    <option value="all">All Payments</option>
                    <option value="Paid">Paid</option>
                    <option value="Unpaid">Unpaid</option>
                </select>

                <button type="button" class="btn btn-secondary btn-sm" onclick="resetOrderFilters()">Reset</button>
            </div>
        </div>

        <%-- ==================================================================== --%>
        <%-- SECTION 3: ORDERS DATA TABLE                                         --%>
        <%-- ==================================================================== --%>
        <table class="data-table" id="orders-data-table" aria-label="Commercial Orders Ledger">
            <thead>
                <tr>
                    <th style="width: 110px;">ORDER ID</th>
                    <th style="width: 105px;">DATE</th>
                    <th style="width: 200px;">CUSTOMER</th>
                    <th>DESCRIPTION &amp; ITEMS</th>
                    <th style="width: 130px; text-align: right;">TOTAL AMOUNT</th>
                    <th style="width: 120px; text-align: center;">FULFILLMENT</th>
                    <th style="width: 105px; text-align: center;">PAYMENT</th>
                    <th style="width: 110px; text-align: center;">ACTION</th>
                </tr>
            </thead>
            <tbody>
                <% foreach (var order in OrderList) { %>
                <tr data-order-id="<%= order.OrderNumber %>" 
                    data-fulfillment="<%= order.FulfillmentStatus %>" 
                    data-payment="<%= order.PaymentStatus %>">
                    <td>
                        <span class="cell-link font-bold" onclick="openOrderModal('<%= order.OrderNumber %>')" title="View packing slip & dispatch record">
                            <%= order.OrderNumber %>
                        </span>
                    </td>
                    <td class="text-secondary"><%= order.OrderDate.ToString("yyyy-MM-dd") %></td>
                    <td>
                        <div class="cell-primary"><%= order.CustomerName %></div>
                        <div class="cell-secondary"><%= order.CustomerCity %> &bull; <%= order.CustomerLiaison %></div>
                    </td>
                    <td>
                        <div class="cell-primary"><%= order.Description %></div>
                        <div class="cell-secondary" style="font-size: 11.5px; color: var(--text-muted);">Dispatch Slip: <%= order.DispatchSlip %></div>
                    </td>
                    <td style="text-align: right;">
                        <span class="cell-amount <%= order.PaymentStatus == "Unpaid" ? "red" : "green" %>">
                            &#8377;<%= order.TotalAmount.ToString("N0") %>
                        </span>
                    </td>
                    <td style="text-align: center;">
                        <span class="badge <%= order.FulfillmentBadgeClass %>"><%= order.FulfillmentStatus %></span>
                    </td>
                    <td style="text-align: center;">
                        <span class="badge <%= order.PaymentBadgeClass %>"><%= order.PaymentStatus %></span>
                    </td>
                    <td style="text-align: center;">
                        <button type="button" class="btn btn-secondary btn-sm" onclick="openOrderModal('<%= order.OrderNumber %>')" title="Inspect order details">
                            View
                        </button>
                    </td>
                </tr>
                <% } %>
            </tbody>
        </table>

        <div class="table-footer" id="orders-table-footer">
            Showing <%= OrderList.Count %> of <%= OrderList.Count %> orders
        </div>

    </div>

    <%-- ==================================================================== --%>
    <%-- SECTION 4: INTERACTIVE ORDER DETAILS MODAL                            --%>
    <%-- ==================================================================== --%>
    <div class="modal fade" id="orderDetailsModal" tabindex="-1" aria-labelledby="orderDetailsModalLabel" aria-hidden="true">
        <div class="modal-dialog modal-lg modal-dialog-centered">
            <div class="modal-content">
                
                <!-- Modal Header -->
                <div class="modal-header">
                    <div>
                        <div style="display: flex; align-items: center; gap: 10px;">
                            <h5 class="modal-title" id="orderDetailsModalLabel" style="font-size: 17px; font-weight: 700; margin: 0;">
                                Order Details &mdash; <span id="modal-order-number">ORD-8840</span>
                            </h5>
                            <span id="modal-fulfillment-badge" class="badge badge-info">In Transit</span>
                            <span id="modal-payment-badge" class="badge badge-success">Paid</span>
                        </div>
                        <div style="font-size: 12px; color: var(--text-secondary); margin-top: 3px;">
                            Official Commercial Dispatch Record &amp; Line Item Packing Slip
                        </div>
                    </div>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>

                <!-- Modal Body -->
                <div class="modal-body">
                    
                    <!-- Logistics Fulfillment Progression -->
                    <div class="logistics-timeline" id="modal-timeline">
                        <div class="timeline-step completed" id="step-ordered">
                            <div class="timeline-icon">&#10003;</div>
                            <div class="timeline-label">Order Placed</div>
                        </div>
                        <div class="timeline-step completed" id="step-dispatched">
                            <div class="timeline-icon">&#10003;</div>
                            <div class="timeline-label">Vault Dispatched</div>
                        </div>
                        <div class="timeline-step active" id="step-transit">
                            <div class="timeline-icon">&#128666;</div>
                            <div class="timeline-label">In Transit</div>
                        </div>
                        <div class="timeline-step" id="step-delivered">
                            <div class="timeline-icon">&#9675;</div>
                            <div class="timeline-label">Delivered</div>
                        </div>
                    </div>

                    <!-- Order Meta Information Grid -->
                    <div class="order-meta-grid">
                        <div class="order-meta-item">
                            <label>CUSTOMER ENTITY</label>
                            <span id="modal-customer-name">S.K. Bullion Corp.</span>
                        </div>
                        <div class="order-meta-item">
                            <label>DESTINATION CITY</label>
                            <span id="modal-customer-city">Mumbai, Maharashtra</span>
                        </div>
                        <div class="order-meta-item">
                            <label>CONTACT LIAISON</label>
                            <span id="modal-customer-contact">Suresh Kothari</span>
                        </div>
                        <div class="order-meta-item">
                            <label>PHONE / DIRECT</label>
                            <span id="modal-customer-phone">+91 98201 55678</span>
                        </div>
                        <div class="order-meta-item">
                            <label>ORDER DATE</label>
                            <span id="modal-order-date">26-Jul-2026</span>
                        </div>
                        <div class="order-meta-item">
                            <label>EST. DELIVERY</label>
                            <span id="modal-est-date">29-Jul-2026</span>
                        </div>
                        <div class="order-meta-item">
                            <label>DISPATCH SLIP</label>
                            <span id="modal-dispatch-slip">DSP-8840-MH</span>
                        </div>
                        <div class="order-meta-item">
                            <label>CARRIER / SECURITY</label>
                            <span id="modal-carrier">Armored Vault Transit</span>
                        </div>
                    </div>

                    <!-- Itemized Order Lines -->
                    <div>
                        <h6 style="font-size: 13px; font-weight: 700; margin-bottom: 8px; color: var(--text-primary);">
                            Itemized Goods Specification
                        </h6>
                        <div class="data-table-wrap" style="border: 1px solid var(--border); margin-bottom: 16px;">
                            <table class="data-table" style="font-size: 13px;">
                                <thead>
                                    <tr>
                                        <th>ITEM / DESCRIPTION</th>
                                        <th>CATEGORY</th>
                                        <th>PURITY</th>
                                        <th style="text-align: right;">QTY</th>
                                        <th style="text-align: right;">UNIT PRICE</th>
                                        <th style="text-align: right;">LINE TOTAL</th>
                                    </tr>
                                </thead>
                                <tbody id="modal-items-tbody">
                                    <!-- Populated dynamically via JavaScript -->
                                </tbody>
                            </table>
                        </div>
                    </div>

                    <!-- Financial Totals Summary -->
                    <div class="invoice-totals">
                        <div class="totals-row">
                            <span>Order Subtotal:</span>
                            <strong id="modal-subtotal">&#8377;1,24,000</strong>
                        </div>
                        <div class="totals-row">
                            <span>Precious Metals GST (3% Bullion Rate included):</span>
                            <strong id="modal-gst">&#8377;3,612</strong>
                        </div>
                        <div class="totals-row total">
                            <span>Grand Total Payable:</span>
                            <span id="modal-total">&#8377;1,24,000</span>
                        </div>
                    </div>

                </div>

                <!-- Modal Footer -->
                <div class="modal-footer" style="justify-content: space-between;">
                    <asp:HiddenField ID="hfSelectedOrder" runat="server" ClientIDMode="Static" />
                    <div style="display: flex; gap: 8px; align-items: center; flex-wrap: wrap;">
                        <span style="font-size: 12px; color: var(--text-secondary);">Update Order:</span>
                        <asp:Button ID="btnMarkInTransit" runat="server" Text="In Transit" CssClass="btn btn-secondary btn-sm" CausesValidation="false" OnClick="btnMarkInTransit_Click" />
                        <asp:Button ID="btnMarkDelivered" runat="server" Text="Mark Delivered" CssClass="btn btn-primary btn-sm" CausesValidation="false" OnClick="btnMarkDelivered_Click" />
                        <asp:Button ID="btnMarkPaid" runat="server" Text="Mark Paid" CssClass="btn btn-success btn-sm" style="background:#10b981;border-color:#10b981;color:#fff;" CausesValidation="false" OnClick="btnMarkPaid_Click" />
                    </div>
                    <div style="display: flex; gap: 8px;">
                        <button type="button" class="btn btn-secondary" onclick="window.print()">
                            <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" style="vertical-align: middle; margin-right: 4px;">
                                <polyline points="6 9 6 2 18 2 18 9"/><path d="M6 18H4a2 2 0 0 1-2-2v-5a2 2 0 0 1 2-2h16a2 2 0 0 1 2 2v5a2 2 0 0 1-2 2h-2"/><rect x="6" y="14" width="12" height="8"/>
                            </svg>
                            Print Slip
                        </button>
                        <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Close</button>
                    </div>
                </div>

            </div>
        </div>
    </div>

</asp:Content>

<asp:Content ID="ScriptsContentArea" ContentPlaceHolderID="ScriptsContent" runat="server">
    <script>
        // Serialized orders data from code-behind (backed by SilverCoreDB)
        const ORDERS_DATA = <%= OrdersJson %>;

        let currentActiveOrder = null;

        /**
         * openOrderModal: Populates and opens the Bootstrap 5 Order Details Modal for a given order ID
         */
        function openOrderModal(orderId) {
            const data = ORDERS_DATA[orderId];
            if (!data) return;

            currentActiveOrder = data;
            const hf = document.getElementById('hfSelectedOrder');
            if (hf) hf.value = data.orderNumber;

            // Populate Header Details
            document.getElementById('modal-order-number').textContent = data.orderNumber;
            
            const fulfillBadge = document.getElementById('modal-fulfillment-badge');
            fulfillBadge.textContent = data.fulfillmentStatus;
            fulfillBadge.className = 'badge ' + (data.fulfillmentStatus === 'Delivered' ? 'badge-success' : (data.fulfillmentStatus === 'In Transit' ? 'badge-info' : 'badge-warning'));

            const payBadge = document.getElementById('modal-payment-badge');
            payBadge.textContent = data.paymentStatus;
            payBadge.className = 'badge ' + (data.paymentStatus === 'Paid' ? 'badge-success' : 'badge-danger');

            const markPaidBtn = document.getElementById('<%= btnMarkPaid.ClientID %>');
            if (markPaidBtn) {
                markPaidBtn.style.display = (data.paymentStatus === 'Paid') ? 'none' : 'inline-block';
            }

            // Populate Meta Fields
            document.getElementById('modal-customer-name').textContent = data.customerName;
            document.getElementById('modal-customer-city').textContent = data.customerCity;
            document.getElementById('modal-customer-contact').textContent = data.customerLiaison;
            document.getElementById('modal-customer-phone').textContent = data.customerPhone;
            document.getElementById('modal-order-date').textContent = data.orderDate;
            document.getElementById('modal-est-date').textContent = data.estDeliveryDate;
            document.getElementById('modal-dispatch-slip').textContent = data.dispatchSlip;
            document.getElementById('modal-carrier').textContent = data.courierPartner;

            // Timeline Progression
            updateTimeline(data.fulfillmentStatus);

            // Populate Items Table
            const tbody = document.getElementById('modal-items-tbody');
            tbody.innerHTML = '';
            data.items.forEach(function (itm) {
                const tr = document.createElement('tr');
                tr.innerHTML = `
                    <td class="cell-primary">${itm.name}</td>
                    <td>${itm.category}</td>
                    <td><span class="badge badge-secondary" style="font-size: 11px;">${itm.purity}</span></td>
                    <td style="text-align: right;">${itm.qty}</td>
                    <td style="text-align: right;">&#8377;${Math.round(itm.unitPrice).toLocaleString('en-IN')}</td>
                    <td style="text-align: right; font-weight: 600;">&#8377;${Math.round(itm.lineTotal).toLocaleString('en-IN')}</td>
                `;
                tbody.appendChild(tr);
            });

            // Financial Summary
            const gst = Math.round(data.totalAmount * 0.03);
            document.getElementById('modal-subtotal').innerHTML = '&#8377;' + Math.round(data.totalAmount).toLocaleString('en-IN');
            document.getElementById('modal-gst').innerHTML = '&#8377;' + gst.toLocaleString('en-IN');
            document.getElementById('modal-total').innerHTML = '&#8377;' + Math.round(data.totalAmount).toLocaleString('en-IN');

            // Show Bootstrap Modal
            const modalEl = document.getElementById('orderDetailsModal');
            const modalInstance = bootstrap.Modal.getOrCreateInstance(modalEl);
            modalInstance.show();
        }

        /**
         * updateTimeline: Visually steps through Ordered -> Dispatched -> In Transit -> Delivered
         */
        function updateTimeline(status) {
            const stepOrdered = document.getElementById('step-ordered');
            const stepDispatched = document.getElementById('step-dispatched');
            const stepTransit = document.getElementById('step-transit');
            const stepDelivered = document.getElementById('step-delivered');

            // Reset
            [stepOrdered, stepDispatched, stepTransit, stepDelivered].forEach(s => s.className = 'timeline-step');

            if (status === 'Delivered') {
                stepOrdered.className = 'timeline-step completed';
                stepDispatched.className = 'timeline-step completed';
                stepTransit.className = 'timeline-step completed';
                stepDelivered.className = 'timeline-step completed';
            } else if (status === 'In Transit') {
                stepOrdered.className = 'timeline-step completed';
                stepDispatched.className = 'timeline-step completed';
                stepTransit.className = 'timeline-step active';
            } else { // Pending
                stepOrdered.className = 'timeline-step completed';
                stepDispatched.className = 'timeline-step active';
            }
        }

        /**
         * updateOrderStatus: Updates the fulfillment status of the currently active order
         */
        function updateOrderStatus(newStatus) {
            if (!currentActiveOrder) return;
            currentActiveOrder.fulfillmentStatus = newStatus;
            
            // Update modal UI
            const fulfillBadge = document.getElementById('modal-fulfillment-badge');
            fulfillBadge.textContent = newStatus;
            fulfillBadge.className = 'badge ' + (newStatus === 'Delivered' ? 'badge-success' : (newStatus === 'In Transit' ? 'badge-info' : 'badge-warning'));
            updateTimeline(newStatus);

            // Update Table Row
            const row = document.querySelector(`tr[data-order-id="${currentActiveOrder.orderNumber}"]`);
            if (row) {
                row.setAttribute('data-fulfillment', newStatus);
                const badgeInRow = row.querySelector('td:nth-child(6) .badge');
                if (badgeInRow) {
                    badgeInRow.textContent = newStatus;
                    badgeInRow.className = 'badge ' + (newStatus === 'Delivered' ? 'badge-success' : (newStatus === 'In Transit' ? 'badge-info' : 'badge-warning'));
                }
            }

            alert(`Order ${currentActiveOrder.orderNumber} fulfillment status updated to: ${newStatus}`);
        }

        /**
         * filterOrdersTable: Instant DOM filtering by search query, fulfillment status, and payment status
         */
        function filterOrdersTable() {
            const query = (document.getElementById('order-search-input').value || '').toLowerCase().trim();
            const fulfillment = document.getElementById('fulfillment-filter').value;
            const payment = document.getElementById('payment-status-filter').value;
            const rows = document.querySelectorAll('#orders-data-table tbody tr');

            let visibleCount = 0;

            rows.forEach(function (row) {
                const text = row.textContent.toLowerCase();
                const rowFulfill = row.getAttribute('data-fulfillment') || '';
                const rowPayment = row.getAttribute('data-payment') || '';

                const matchesQuery = query === '' || text.indexOf(query) !== -1;
                const matchesFulfill = fulfillment === 'all' || rowFulfill === fulfillment;
                const matchesPayment = payment === 'all' || rowPayment === payment;

                if (matchesQuery && matchesFulfill && matchesPayment) {
                    row.style.display = '';
                    visibleCount++;
                } else {
                    row.style.display = 'none';
                }
            });

            const footer = document.getElementById('orders-table-footer');
            if (footer) {
                footer.textContent = `Showing ${visibleCount} of ${rows.length} orders`;
            }
        }

        /**
         * resetOrderFilters: Clears all active filters
         */
        function resetOrderFilters() {
            document.getElementById('order-search-input').value = '';
            document.getElementById('fulfillment-filter').value = 'all';
            document.getElementById('payment-status-filter').value = 'all';
            filterOrdersTable();
        }

        // ====================================================================
        // ON PAGE LOAD: Handle URL Query Parameters (Deep-linking)
        // ====================================================================
        document.addEventListener('DOMContentLoaded', function () {
            const initialQuery = "<%= Server.HtmlEncode(InitialSearchQuery ?? "") %>";
            if (initialQuery) {
                const searchEl = document.getElementById('order-search-input');
                if (searchEl) {
                    searchEl.value = initialQuery;
                    filterOrdersTable();
                }
            }

            // Check for initial status filter
            const initialStatus = "<%= Server.HtmlEncode(InitialStatusFilter ?? "") %>";
            if (initialStatus) {
                const selectEl = document.getElementById('fulfillment-filter');
                if (selectEl) {
                    selectEl.value = initialStatus;
                    filterOrdersTable();
                }
            }

            // Check for target order ID (?id=ORD-8840) to auto-open modal
            const targetId = "<%= Server.HtmlEncode(TargetOrderId ?? "") %>";
            if (targetId && ORDERS_DATA[targetId]) {
                setTimeout(function () {
                    openOrderModal(targetId);
                }, 200);
            }
        });
    </script>
</asp:Content>
