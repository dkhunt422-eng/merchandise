<%@ Page Title="My Orders | SilverCore Customer Portal" Language="C#" MasterPageFile="~/Customer/CustomerMaster.Master" AutoEventWireup="true" CodeBehind="MyOrders.aspx.cs" Inherits="merchandise.Customer.MyOrders" %>

<%-- 
    ========================================================================
    SILVERCORE CLIENT COMMERCE PLATFORM - MY ORDERS
    ========================================================================
    File: Customer/MyOrders.aspx
    Purpose: Provides authenticated clients with an end-to-end audit ledger of all
             silver bullion, granules, and jewelry purchases. Allows multi-factor
             filtering across order status and payment settlement classification.
    Key Sections:
      1. KPI Metrics Bar (4 cards): Total Orders, Delivered, In Transit, and Unpaid Amount.
      2. Interactive Search & Multi-Filter Toolbar: Text search + Status & Payment dropdowns.
      3. Data Table (id="orders-table"): 6-column comprehensive order history with badges.
      4. Client-side Interactive Filter Script: Real-time multi-dimensional DOM filtering.
    ========================================================================
--%>

<asp:Content ID="HeadContentArea" ContentPlaceHolderID="HeadContent" runat="server">
    <%-- Page-specific CSS enhancements for orders ledger --%>
    <style>
        .filter-controls-group {
            display: flex;
            align-items: center;
            gap: 12px;
            flex-wrap: wrap;
        }
    </style>
</asp:Content>

<asp:Content ID="MainContentArea" ContentPlaceHolderID="MainContent" runat="server">
    
    <%-- ==================================================================== --%>
    <%-- SECTION 1: ORDERS SUMMARY STAT CARDS                                 --%>
    <%-- Description: 4 KPI cards presenting aggregated order counts, delivery --%>
    <%--              ratios, active logistics, and outstanding balances.     --%>
    <%-- ==================================================================== --%>
    <!-- STATS CARDS: Summary metrics reflecting customer order history and billing obligations -->
    <div class="stats-row">
        <!-- Stat 1: Total Orders (Blue Accent) -->
        <div class="stat-card blue">
            <div class="stat-label">Total Orders</div>
            <div class="stat-value blue">6</div>
            <div class="stat-sub">Lifetime orders placed</div>
        </div>

        <!-- Stat 2: Delivered (Green Accent) -->
        <div class="stat-card green">
            <div class="stat-label">Delivered</div>
            <div class="stat-value green">6</div>
            <div class="stat-sub">100% completion rate</div>
        </div>

        <!-- Stat 3: In Transit (Blue Accent) -->
        <div class="stat-card blue">
            <div class="stat-label">In Transit</div>
            <div class="stat-value blue">0</div>
            <div class="stat-sub">Active logistics shipments</div>
        </div>

        <!-- Stat 4: Unpaid Amount (Red Accent - Debt Indicator) -->
        <div class="stat-card red">
            <div class="stat-label">Unpaid Amount</div>
            <div class="stat-value red">&#8377;124K</div>
            <div class="stat-sub">2 invoices pending payment</div>
        </div>
    </div>

    <%-- ==================================================================== --%>
    <%-- SECTION 2: TABLE WRAPPER WITH SEARCH & MULTI-FILTER TOOLBAR           --%>
    <%-- Description: Responsive controls allowing instant query by keyword,  --%>
    <%--              fulfillment status, or payment settlement.              --%>
    <%-- ==================================================================== --%>
    <div class="data-table-wrap">
        
        <!-- TABLE TOOLBAR: Search box, fulfillment dropdown, and payment status dropdown -->
        <div class="table-toolbar">
            <!-- Left: Search input field -->
            <div class="search-input-wrap" style="width: 320px;">
                <svg class="search-icon" width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                    <circle cx="11" cy="11" r="8"/><line x1="21" y1="21" x2="16.65" y2="16.65"/>
                </svg>
                <input type="text" id="orders-search" placeholder="Search orders by ID or item..." onkeyup="applyOrderFilters()" />
            </div>

            <!-- Right: Filter dropdown controls -->
            <div class="filter-controls-group">
                <!-- Status Filter Dropdown (Delivered / In Transit / Pending) -->
                <select id="status-filter" class="form-control" style="width: 160px; font-size: 13px;" onchange="applyOrderFilters()">
                    <option value="all">All Fulfillment</option>
                    <option value="Delivered">Delivered</option>
                    <option value="In Transit">In Transit</option>
                    <option value="Pending">Pending</option>
                </select>

                <!-- Payment Filter Dropdown (Paid / Unpaid) -->
                <select id="payment-filter" class="form-control" style="width: 140px; font-size: 13px;" onchange="applyOrderFilters()">
                    <option value="all">All Payments</option>
                    <option value="Paid">Paid</option>
                    <option value="Unpaid">Unpaid</option>
                </select>

                <!-- Reset Filters Button -->
                <button type="button" class="btn btn-secondary btn-sm" onclick="resetOrderFilters()">Reset</button>
            </div>
        </div>

        <%-- ==================================================================== --%>
        <%-- SECTION 3: ORDERS DATA TABLE                                         --%>
        <%-- Description: 6-column comprehensive table detailing historical       --%>
        <%--              orders, bullion specifications, amounts, and badges.    --%>
        <%-- ==================================================================== --%>
        <!-- DATA TABLE: Tabular history of customer orders with DOM filter attributes -->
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
                <!-- ROW 1: ORD-8841 (2026-07-28 | Fine Silver Bars (12kg) | &#8377;36,800 | Delivered | Paid) -->
                <tr data-status="Delivered" data-payment="Paid">
                    <td><span class="cell-link" onclick="viewOrderDetails('ORD-8841')">ORD-8841</span></td>
                    <td class="text-secondary">2026-07-28</td>
                    <td>
                        <div class="cell-primary">Fine Silver Bars (12kg)</div>
                        <div class="cell-secondary">999 Fine Bullion &middot; Dispatch Slip #DSP-881</div>
                    </td>
                    <td style="text-align: right;"><span class="cell-amount">&#8377;36,800</span></td>
                    <td style="text-align: center;"><span class="badge badge-success">Delivered</span></td>
                    <td style="text-align: center;"><span class="badge badge-success">Paid</span></td>
                </tr>

                <!-- ROW 2: ORD-8762 (2026-07-10 | 925 Sterling Chain Bulk | &#8377;58,400 | Delivered | Paid) -->
                <tr data-status="Delivered" data-payment="Paid">
                    <td><span class="cell-link" onclick="viewOrderDetails('ORD-8762')">ORD-8762</span></td>
                    <td class="text-secondary">2026-07-10</td>
                    <td>
                        <div class="cell-primary">925 Sterling Chain Bulk</div>
                        <div class="cell-secondary">18" Machine Link Chains &middot; Dispatch Slip #DSP-812</div>
                    </td>
                    <td style="text-align: right;"><span class="cell-amount">&#8377;58,400</span></td>
                    <td style="text-align: center;"><span class="badge badge-success">Delivered</span></td>
                    <td style="text-align: center;"><span class="badge badge-success">Paid</span></td>
                </tr>

                <!-- ROW 3: ORD-8690 (2026-06-24 | Fine Silver Bar 1kg &times;15 | &#8377;46,200 | Delivered | Unpaid) -->
                <tr data-status="Delivered" data-payment="Unpaid">
                    <td><span class="cell-link" onclick="viewOrderDetails('ORD-8690')">ORD-8690</span></td>
                    <td class="text-secondary">2026-06-24</td>
                    <td>
                        <div class="cell-primary">Fine Silver Bar 1kg &times;15</div>
                        <div class="cell-secondary">999 Fine Minted Cast Bars &middot; Dispatch Slip #DSP-744</div>
                    </td>
                    <td style="text-align: right;"><span class="cell-amount red font-bold">&#8377;46,200</span></td>
                    <td style="text-align: center;"><span class="badge badge-success">Delivered</span></td>
                    <td style="text-align: center;"><span class="badge badge-danger">Unpaid</span></td>
                </tr>

                <!-- ROW 4: ORD-8601 (2026-06-05 | Silver Granules 8kg | &#8377;77,800 | Delivered | Unpaid) -->
                <tr data-status="Delivered" data-payment="Unpaid">
                    <td><span class="cell-link" onclick="viewOrderDetails('ORD-8601')">ORD-8601</span></td>
                    <td class="text-secondary">2026-06-05</td>
                    <td>
                        <div class="cell-primary">Silver Granules 8kg</div>
                        <div class="cell-secondary">999.9 Ultra-Fine Casting Grain &middot; Dispatch Slip #DSP-690</div>
                    </td>
                    <td style="text-align: right;"><span class="cell-amount red font-bold">&#8377;77,800</span></td>
                    <td style="text-align: center;"><span class="badge badge-success">Delivered</span></td>
                    <td style="text-align: center;"><span class="badge badge-danger">Unpaid</span></td>
                </tr>

                <!-- ROW 5: ORD-8512 (2026-05-18 | 925 Sterling Bracelet Set &times;20 | &#8377;38,400 | Delivered | Paid) -->
                <tr data-status="Delivered" data-payment="Paid">
                    <td><span class="cell-link" onclick="viewOrderDetails('ORD-8512')">ORD-8512</span></td>
                    <td class="text-secondary">2026-05-18</td>
                    <td>
                        <div class="cell-primary">925 Sterling Bracelet Set &times;20</div>
                        <div class="cell-secondary">Hallmarked Traditional Bangle Sets &middot; Dispatch Slip #DSP-621</div>
                    </td>
                    <td style="text-align: right;"><span class="cell-amount">&#8377;38,400</span></td>
                    <td style="text-align: center;"><span class="badge badge-success">Delivered</span></td>
                    <td style="text-align: center;"><span class="badge badge-success">Paid</span></td>
                </tr>

                <!-- ROW 6: ORD-8430 (2026-04-30 | Fine Silver Rounds 200oz | &#8377;62,000 | Delivered | Paid) -->
                <tr data-status="Delivered" data-payment="Paid">
                    <td><span class="cell-link" onclick="viewOrderDetails('ORD-8430')">ORD-8430</span></td>
                    <td class="text-secondary">2026-04-30</td>
                    <td>
                        <div class="cell-primary">Fine Silver Rounds 200oz</div>
                        <div class="cell-secondary">1oz Minted Bullion Medallions &middot; Dispatch Slip #DSP-588</div>
                    </td>
                    <td style="text-align: right;"><span class="cell-amount">&#8377;62,000</span></td>
                    <td style="text-align: center;"><span class="badge badge-success">Delivered</span></td>
                    <td style="text-align: center;"><span class="badge badge-success">Paid</span></td>
                </tr>
            </tbody>
        </table>

        <!-- TABLE FOOTER: Total count indicator -->
        <div class="table-footer" id="orders-table-footer">
            Showing 6 of 6 orders
        </div>
    </div>

</asp:Content>

<asp:Content ID="ScriptsContentArea" ContentPlaceHolderID="ScriptsContent" runat="server">
    <%-- ==================================================================== --%>
    <%-- SECTION 4: CLIENT-SIDE FILTERING & INTERACTIVITY SCRIPTS             --%>
    <%-- Description: Evaluates text query, status filter, and payment filter --%>
    <%--              simultaneously, updating row visibility and footer count.--%>
    <%-- ==================================================================== --%>
    <script>
        /**
         * applyOrderFilters:
         * Evaluates all three filter criteria (Search query, Fulfillment Status, and Payment Status)
         * in a single pass to provide instantaneous client-side record slicing.
         */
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

            // Update footer tally
            const footerEl = document.getElementById('orders-table-footer');
            if (footerEl) {
                footerEl.textContent = 'Showing ' + visibleCount + ' of 6 orders';
            }
        }

        /**
         * resetOrderFilters:
         * Resets all search and filter dropdowns back to their default values and reveals all rows.
         */
        function resetOrderFilters() {
            document.getElementById('orders-search').value = '';
            document.getElementById('status-filter').value = 'all';
            document.getElementById('payment-filter').value = 'all';
            applyOrderFilters();
        }

        /**
         * viewOrderDetails:
         * Provides an interactive alert simulating viewing the line item packing slip and delivery receipt.
         */
        function viewOrderDetails(orderId) {
            alert('Loading order packing slip and invoice details for ' + orderId + '...\nFulfillment confirmed via Secure Bullion Logistics.');
        }
    </script>
</asp:Content>
