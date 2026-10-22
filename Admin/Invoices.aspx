<%@ Page Title="Invoices | SilverCore" Language="C#" MasterPageFile="~/Admin/AdminMaster.Master" AutoEventWireup="true" CodeBehind="Invoices.aspx.cs" Inherits="merchandise.Admin.Invoices" %>

<%-- 
    ========================================================================
    SILVERCORE MERCHANT ADMINISTRATION PLATFORM - INVOICES & BILLING
    ========================================================================
    File: Admin/Invoices.aspx
    Purpose: Provides the enterprise billing and invoicing dashboard for administrators.
             Allows merchants to track receivables, filter by payment status and date range,
             export digital tax invoices, and generate new GST-compliant multi-item bullion invoices.
    Architecture:
      - Inherits from AdminMaster.Master for standard sidebar navigation and chrome.
      - Uses Bootstrap 5 modal for the interactive "+ New Invoice" creation dialog.
      - Interacts with Scripts/silvercore.js for dynamic line item addition and automatic GST calculation.
    ========================================================================
--%>

<asp:Content ID="HeadContentArea" ContentPlaceHolderID="HeadContent" runat="server">
    <%-- Page-specific meta tags and styling adjustments if required --%>
    <style>
        /* Ensures action button alignment within the table toolbar */
        .toolbar-actions {
            display: flex;
            align-items: center;
            gap: 10px;
        }
        /* Custom date picker alignment for financial queries */
        .date-filter-group {
            display: flex;
            align-items: center;
            gap: 8px;
        }
    </style>
</asp:Content>

<asp:Content ID="MainContentArea" ContentPlaceHolderID="MainContent" runat="server">
    
    <%-- ==================================================================== --%>
    <%-- SECTION 1: STATS KPI CARDS                                           --%>
    <%-- Description: 3-column summary cards displaying aggregated receivables --%>
    <%--              split across Paid, Pending, and Overdue financial buckets --%>
    <%-- ==================================================================== --%>
    <!-- STATS CARDS: Shows summary KPIs for total collected, pending, and delinquent receivables -->
    <div class="stats-row stats-row-3">
        <!-- Stat Card 1: Total Paid (Success / Green Accent) -->
        <div class="stat-card green">
            <div class="stat-label">Total Paid</div>
            <div class="stat-value green">&#8377;1,45,360</div>
            <div class="stat-sub">3 invoices settled</div>
        </div>

        <!-- Stat Card 2: Pending Receivables (Warning / Orange Accent) -->
        <div class="stat-card orange">
            <div class="stat-label">Pending</div>
            <div class="stat-value orange">&#8377;24,216</div>
            <div class="stat-sub">1 invoice awaiting settlement</div>
        </div>

        <!-- Stat Card 3: Overdue Accounts (Danger / Red Accent) -->
        <div class="stat-card red">
            <div class="stat-label">Overdue</div>
            <div class="stat-value red">&#8377;59,756</div>
            <div class="stat-sub">1 invoice overdue (>15 days)</div>
        </div>
    </div>

    <%-- ==================================================================== --%>
    <%-- SECTION 2: TABLE CONTAINER & CONTROLS                                --%>
    <%-- Description: Table wrapper with interactive search bar, status filter,--%>
    <%--              date-range inputs, and "+ New Invoice" modal launcher.  --%>
    <%-- ==================================================================== --%>
    <div class="data-table-wrap">
        
        <!-- TOOLBAR: Live search input, status dropdown filter, and new invoice button -->
        <div class="table-toolbar">
            <!-- Left: Search Box (bound to silvercore.js filterTable for instant DOM filtering) -->
            <div class="search-input-wrap" style="width: 340px;">
                <svg class="search-icon" width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                    <circle cx="11" cy="11" r="8"/><line x1="21" y1="21" x2="16.65" y2="16.65"/>
                </svg>
                <input type="text" id="inv-invoice-search" placeholder="Search by invoice ID, client, or items..." />
            </div>

            <!-- Right: Filter controls and modal launcher trigger -->
            <div class="toolbar-actions">
                <!-- Status Filter Dropdown: allows filtering by Paid, Pending, or Overdue -->
                <select id="invoice-status-filter" class="form-control" style="width: 150px; font-size: 13px;" onchange="filterInvoicesByStatus()">
                    <option value="all">All Statuses</option>
                    <option value="Paid">Paid</option>
                    <option value="Pending">Pending</option>
                    <option value="Overdue">Overdue</option>
                </select>

                <!-- "+ New Invoice" Button: Launches the Bootstrap 5 creation modal dialog -->
                <button type="button" class="btn btn-primary" data-bs-toggle="modal" data-bs-target="#createInvoiceModal">
                    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5">
                        <line x1="12" y1="5" x2="12" y2="19"/><line x1="5" y1="12" x2="19" y2="12"/>
                    </svg>
                    + New Invoice
                </button>
            </div>
        </div>

        <!-- DATE FILTER ROW: Enables range-based financial period auditing -->
        <div class="date-filter-row">
            <span class="filter-label">Financial Date Range:</span>
            <div class="date-filter-group">
                <input type="date" class="date-input" id="date-from" value="2026-07-01" />
                <span class="filter-label">To</span>
                <input type="date" class="date-input" id="date-to" value="2026-08-31" />
            </div>
            <button type="button" class="btn btn-secondary btn-sm" onclick="applyDateFilter()">Filter Dates</button>
            <button type="button" class="btn btn-icon btn-sm" onclick="resetFilters()" title="Reset search & date filters">Reset</button>
        </div>

        <%-- ==================================================================== --%>
        <%-- SECTION 3: INVOICES DATA TABLE                                       --%>
        <%-- Description: 7-column tabular ledger showing invoice ID, client,     --%>
        <%--              line-item summaries, transaction dates, amount, and pdf --%>
        <%-- ==================================================================== --%>
        <!-- DATA TABLE: Tabular ledger displaying invoices with real-time DOM search hooks -->
        <table class="data-table" id="invoices-table">
            <thead>
                <tr>
                    <th style="width: 120px;">INVOICE ID</th>
                    <th style="width: 180px;">CLIENT</th>
                    <th>ITEMS / DESCRIPTION</th>
                    <th style="width: 110px;">DATE</th>
                    <th style="width: 120px; text-align: right;">AMOUNT</th>
                    <th style="width: 110px; text-align: center;">STATUS</th>
                    <th style="width: 130px; text-align: center;">DOWNLOAD</th>
                </tr>
            </thead>
            <tbody>
                <!-- ROW 1: INV-1001 (Priya Ornaments - Paid) -->
                <tr data-status="Paid">
                    <td><span class="cell-link" onclick="openInvoicePreview('INV-1001')">INV-1001</span></td>
                    <td>
                        <div class="cell-primary">Priya Ornaments</div>
                        <div class="cell-secondary">Client #C-102X &middot; Mumbai</div>
                    </td>
                    <td>925 Sterling Chain &times;10, Filigree Pendant &times;20</td>
                    <td>2026-07-28</td>
                    <td style="text-align: right;"><span class="cell-amount green">&#8377;2,720</span></td>
                    <td style="text-align: center;"><span class="badge badge-success">Paid</span></td>
                    <td style="text-align: center;">
                        <button type="button" class="btn-download" onclick="downloadInvoicePdf('INV-1001', 'Priya Ornaments')">
                            <svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                <path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4"/><polyline points="7 10 12 15 17 10"/><line x1="12" y1="15" x2="12" y2="3"/>
                            </svg>
                            Download
                        </button>
                    </td>
                </tr>

                <!-- ROW 2: INV-1002 (S.K. Bullion Corp. - Paid) -->
                <tr data-status="Paid">
                    <td><span class="cell-link" onclick="openInvoicePreview('INV-1002')">INV-1002</span></td>
                    <td>
                        <div class="cell-primary">S.K. Bullion Corp.</div>
                        <div class="cell-secondary">Client #C-104B &middot; Delhi</div>
                    </td>
                    <td>999 Fine Silver Bar 1kg &times;40</td>
                    <td>2026-07-22</td>
                    <td style="text-align: right;"><span class="cell-amount green">&#8377;1,27,744</span></td>
                    <td style="text-align: center;"><span class="badge badge-success">Paid</span></td>
                    <td style="text-align: center;">
                        <button type="button" class="btn-download" onclick="downloadInvoicePdf('INV-1002', 'S.K. Bullion Corp.')">
                            <svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                <path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4"/><polyline points="7 10 12 15 17 10"/><line x1="12" y1="15" x2="12" y2="3"/>
                            </svg>
                            Download
                        </button>
                    </td>
                </tr>

                <!-- ROW 3: INV-1003 (Anand Jewellers - Pending) -->
                <tr data-status="Pending">
                    <td><span class="cell-link" onclick="openInvoicePreview('INV-1003')">INV-1003</span></td>
                    <td>
                        <div class="cell-primary">Anand Jewellers</div>
                        <div class="cell-secondary">Client #C-108A &middot; Ahmedabad</div>
                    </td>
                    <td>925 Sterling Bracelet Set &times;12</td>
                    <td>2026-08-01</td>
                    <td style="text-align: right;"><span class="cell-amount orange">&#8377;24,216</span></td>
                    <td style="text-align: center;"><span class="badge badge-warning">Pending</span></td>
                    <td style="text-align: center;">
                        <button type="button" class="btn-download" onclick="downloadInvoicePdf('INV-1003', 'Anand Jewellers')">
                            <svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                <path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4"/><polyline points="7 10 12 15 17 10"/><line x1="12" y1="15" x2="12" y2="3"/>
                            </svg>
                            Download
                        </button>
                    </td>
                </tr>

                <!-- ROW 4: INV-1004 (Nakoda Silver - Overdue) -->
                <tr data-status="Overdue">
                    <td><span class="cell-link" onclick="openInvoicePreview('INV-1004')">INV-1004</span></td>
                    <td>
                        <div class="cell-primary">Nakoda Silver</div>
                        <div class="cell-secondary">Client #C-112Z &middot; Surat</div>
                    </td>
                    <td>Fine Silver Granules 5kg</td>
                    <td>2026-07-10</td>
                    <td style="text-align: right;"><span class="cell-amount red">&#8377;59,756</span></td>
                    <td style="text-align: center;"><span class="badge badge-danger">Overdue</span></td>
                    <td style="text-align: center;">
                        <button type="button" class="btn-download" onclick="downloadInvoicePdf('INV-1004', 'Nakoda Silver')">
                            <svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                <path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4"/><polyline points="7 10 12 15 17 10"/><line x1="12" y1="15" x2="12" y2="3"/>
                            </svg>
                            Download
                        </button>
                    </td>
                </tr>

                <!-- ROW 5: INV-1005 (Heritage Silverware - Paid) -->
                <tr data-status="Paid">
                    <td><span class="cell-link" onclick="openInvoicePreview('INV-1005')">INV-1005</span></td>
                    <td>
                        <div class="cell-primary">Heritage Silverware</div>
                        <div class="cell-secondary">Client #C-119F &middot; Jaipur</div>
                    </td>
                    <td>Dinner Spoon Set &times;6, Tea Service &times;2</td>
                    <td>2026-07-30</td>
                    <td style="text-align: right;"><span class="cell-amount green">&#8377;14,896</span></td>
                    <td style="text-align: center;"><span class="badge badge-success">Paid</span></td>
                    <td style="text-align: center;">
                        <button type="button" class="btn-download" onclick="downloadInvoicePdf('INV-1005', 'Heritage Silverware')">
                            <svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                <path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4"/><polyline points="7 10 12 15 17 10"/><line x1="12" y1="15" x2="12" y2="3"/>
                            </svg>
                            Download
                        </button>
                    </td>
                </tr>
            </tbody>
        </table>

        <!-- TABLE FOOTER: Record count summary and audit confirmation -->
        <div class="table-footer">
            Showing 5 of 5 invoices &middot; Financial Year 2026-27 &middot; GST Registered Tax Invoices
        </div>
    </div>

    <%-- ==================================================================== --%>
    <%-- SECTION 4: CREATE INVOICE MODAL                                      --%>
    <%-- Description: Bootstrap 5 modal enabling dynamic multi-line item       --%>
    <%--              invoice creation with real-time 3% GST calculation.     --%>
    <%-- ==================================================================== --%>
    <!-- MODAL: Create New Tax Invoice Dialog -->
    <div class="modal fade" id="createInvoiceModal" tabindex="-1" aria-labelledby="createInvoiceModalLabel" aria-hidden="true">
        <div class="modal-dialog modal-lg modal-dialog-centered">
            <div class="modal-content">
                
                <!-- MODAL HEADER: Title and Dismiss Button -->
                <div class="modal-header">
                    <div>
                        <h5 class="modal-title" id="createInvoiceModalLabel">Create New Tax Invoice</h5>
                        <div class="cell-secondary" style="margin-top: 2px;">Generate a GST-compliant bullion invoice with workshop dispatch tracking</div>
                    </div>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>

                <!-- MODAL BODY: Interactive form fields for client, items, date, notes, and workshop specs -->
                <div class="modal-body">
                    
                    <!-- FORM FIELD 1: Client Selection Dropdown -->
                    <div class="form-group">
                        <label class="form-label" for="inv-client-select">Client / Debtor Account *</label>
                        <select class="form-control" id="inv-client-select" required>
                            <option value="">Select client...</option>
                            <option value="Priya Ornaments">Priya Ornaments (Mumbai) &mdash; C-102X</option>
                            <option value="S.K. Bullion Corp.">S.K. Bullion Corp. (Delhi) &mdash; C-104B</option>
                            <option value="Anand Jewellers">Anand Jewellers (Ahmedabad) &mdash; C-108A</option>
                            <option value="Nakoda Silver">Nakoda Silver (Surat) &mdash; C-112Z</option>
                            <option value="Heritage Silverware">Heritage Silverware (Jaipur) &mdash; C-119F</option>
                        </select>
                    </div>

                    <!-- FORM FIELD 2: Line Items Section (supports dynamic rows via silvercore.js) -->
                    <div class="form-group">
                        <label class="form-label">Items &amp; Description *</label>
                        <div class="invoice-line-items">
                            
                            <!-- Header labels for line item columns -->
                            <div class="line-item-row" style="margin-bottom: 4px;">
                                <span class="col-label">Item / Purity Specification</span>
                                <span class="col-label" style="text-align: center;">Qty</span>
                                <span class="col-label" style="text-align: right;">Subtotal</span>
                                <span></span>
                            </div>

                            <!-- Line Items Container: dynamically appended rows will be placed here -->
                            <div id="line-items-container">
                                <!-- First default line item row (id="line-1") -->
                                <div class="line-item-row" id="line-1">
                                    <!-- Select item dropdown: values match inventory unit rates in INR -->
                                    <select class="form-control line-item-select" onchange="calcInvoiceLine(1)">
                                        <option value="">Select item...</option>
                                        <option value="308">999 Fine Silver Bar 1kg &mdash; 999 Fine (&#8377;308)</option>
                                        <option value="154">999 Fine Silver Bar 500g &mdash; 999 Fine (&#8377;154)</option>
                                        <option value="132">925 Sterling Chain &ndash; 18" &mdash; 925 Sterling (&#8377;132)</option>
                                        <option value="196">925 Sterling Bracelet Set &mdash; 925 Sterling (&#8377;196)</option>
                                        <option value="320">Dinner Spoon Set (6pc) &mdash; 800 Silver (&#8377;320)</option>
                                        <option value="39">1oz Silver Eagle Coin &mdash; 999 Fine (&#8377;39)</option>
                                        <option value="1156">Fine Silver Granules &mdash; 999.9 Fine (&#8377;1,156)</option>
                                        <option value="70">Filigree Pendant &mdash; 925 Sterling (&#8377;70)</option>
                                        <option value="39">999 Fine Silver Round 1oz &mdash; 999 Fine (&#8377;39)</option>
                                    </select>
                                    
                                    <!-- Line item quantity input -->
                                    <input type="number" class="form-control line-item-qty" id="qty-1" min="1" value="1" onchange="calcInvoiceLine(1)" />
                                    
                                    <!-- Read-only computed subtotal for line 1 -->
                                    <input type="text" class="form-control" id="sub-1" placeholder="&#8377;0" readonly style="text-align: right;" />
                                    
                                    <!-- Remove button: hidden on first row to guarantee at least 1 item -->
                                    <button type="button" class="remove-line-btn" style="visibility:hidden;" title="Cannot remove primary line">&times;</button>
                                </div>
                            </div>

                            <!-- Dynamic line item append button: triggers silvercore.js initInvoiceModal event -->
                            <button type="button" class="add-line-btn" id="add-line-btn" onclick="return false;">
                                <svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5">
                                    <line x1="12" y1="5" x2="12" y2="19"/><line x1="5" y1="12" x2="19" y2="12"/>
                                </svg>
                                + Add Line Item
                            </button>
                        </div>
                    </div>

                    <!-- FORM FIELD 3: Totals Computation Box (Subtotal, GST 3%, and Total) -->
                    <div class="invoice-totals">
                        <div class="totals-row">
                            <span>Subtotal:</span>
                            <strong id="inv-subtotal">&#8377;0</strong>
                        </div>
                        <div class="totals-row">
                            <span>GST (3% Bullion / Precious Metal Rate):</span>
                            <strong id="inv-gst">&#8377;0</strong>
                        </div>
                        <div class="totals-row total">
                            <span>Grand Total Payable:</span>
                            <span id="inv-total">&#8377;0</span>
                        </div>
                    </div>

                    <!-- FORM FIELD 4: Date Picker & Payment Term Grid -->
                    <div class="form-row form-row-2 mt-16">
                        <div class="form-group">
                            <label class="form-label" for="inv-date-picker">Invoice Date *</label>
                            <input type="date" class="form-control" id="inv-date-picker" value="2026-08-01" required />
                        </div>
                        <div class="form-group">
                            <label class="form-label" for="inv-terms-select">Payment Terms</label>
                            <select class="form-control" id="inv-terms-select">
                                <option value="immediate">Immediate / RTGS Settlement</option>
                                <option value="net15">Net 15 Days</option>
                                <option value="net30" selected>Net 30 Days</option>
                                <option value="advance">100% Advance Payment</option>
                            </select>
                        </div>
                    </div>

                    <!-- FORM FIELD 5: Optional Notes & Remarks Textarea -->
                    <div class="form-group">
                        <label class="form-label" for="inv-notes-textarea">Notes &amp; Internal Instructions (Optional)</label>
                        <textarea class="form-control" id="inv-notes-textarea" rows="2" placeholder="e.g., Transit vault insurance covered under SilverCore Logistics Policy #VLT-881..."></textarea>
                    </div>

                    <!-- FORM FIELD 6: Workshop Details Section -->
                    <!-- WORKSHOP DETAILS: Captures assay certification, artisan team, and dispatch security vault -->
                    <div class="workshop-section">
                        <div class="workshop-label">Workshop &amp; Fulfillment Dispatch Specifications</div>
                        <div class="form-row form-row-3">
                            <div class="form-group">
                                <label class="form-label">Assay / Hallmarking Center</label>
                                <input type="text" class="form-control" id="inv-assay-center" value="BIS Center Unit 4, SEEPZ" />
                            </div>
                            <div class="form-group">
                                <label class="form-label">Artisan Reference</label>
                                <input type="text" class="form-control" id="inv-artisan-ref" value="Master Silversmith Unit B" />
                            </div>
                            <div class="form-group">
                                <label class="form-label">Dispatch Vault</label>
                                <input type="text" class="form-control" id="inv-dispatch-vault" value="Vault #2 (Bullion Lock)" />
                            </div>
                        </div>
                    </div>

                </div>

                <!-- MODAL FOOTER: Cancel and Submission action triggers -->
                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancel</button>
                    <button type="button" class="btn btn-primary" id="btn-save-invoice" onclick="handleCreateInvoiceSubmit()">
                        <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                            <path d="M19 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h11l5 5v11a2 2 0 0 1-2 2z"/>
                            <polyline points="17 21 17 13 7 13 7 21"/>
                            <polyline points="7 3 7 8 15 8"/>
                        </svg>
                        Create Invoice
                    </button>
                </div>

            </div>
        </div>
    </div>

</asp:Content>

<asp:Content ID="ScriptsContentArea" ContentPlaceHolderID="ScriptsContent" runat="server">
    <%-- ==================================================================== --%>
    <%-- SECTION 5: CLIENT-SIDE INTERACTIVITY SCRIPTS                         --%>
    <%-- Description: Handles live status filtering, modal validation, and    --%>
    <%--              simulated tax invoice generation / PDF downloads.       --%>
    <%-- ==================================================================== --%>
    <script>
        /**
         * filterInvoicesByStatus:
         * Filters the table rows based on the selected value in the status dropdown (Paid, Pending, Overdue).
         */
        function filterInvoicesByStatus() {
            const dropdown = document.getElementById('invoice-status-filter');
            const selectedStatus = dropdown.value;
            const rows = document.querySelectorAll('#invoices-table tbody tr');

            rows.forEach(function (row) {
                const status = row.getAttribute('data-status');
                if (selectedStatus === 'all' || status === selectedStatus) {
                    row.style.display = '';
                } else {
                    row.style.display = 'none';
                }
            });
        }

        /**
         * applyDateFilter:
         * Filters table rows by evaluating whether the row date falls between the date-from and date-to inputs.
         */
        function applyDateFilter() {
            const fromVal = document.getElementById('date-from').value;
            const toVal = document.getElementById('date-to').value;
            if (!fromVal || !toVal) return;

            const fromDate = new Date(fromVal);
            const toDate = new Date(toVal);
            const rows = document.querySelectorAll('#invoices-table tbody tr');

            rows.forEach(function (row) {
                const dateText = row.cells[3].textContent.trim();
                const rowDate = new Date(dateText);
                if (rowDate >= fromDate && rowDate <= toDate) {
                    row.style.display = '';
                } else {
                    row.style.display = 'none';
                }
            });
        }

        /**
         * resetFilters:
         * Clears all filter inputs and restores table rows to the default fully-visible state.
         */
        function resetFilters() {
            document.getElementById('inv-invoice-search').value = '';
            document.getElementById('invoice-status-filter').value = 'all';
            document.getElementById('date-from').value = '2026-07-01';
            document.getElementById('date-to').value = '2026-08-31';

            const rows = document.querySelectorAll('#invoices-table tbody tr');
            rows.forEach(r => r.style.display = '');
        }

        /**
         * downloadInvoicePdf:
         * Simulates generating and downloading a GST-compliant tax invoice PDF document.
         */
        function downloadInvoicePdf(invoiceId, clientName) {
            alert('Generating GST Tax Invoice for ' + invoiceId + ' (' + clientName + ')...\nYour PDF download will begin shortly.');
        }

        /**
         * openInvoicePreview:
         * Simulates an interactive drill-down modal or page navigation for a specific invoice number.
         */
        function openInvoicePreview(invoiceId) {
            alert('Opening digital tax invoice view for ' + invoiceId + '.');
        }

        /**
         * handleCreateInvoiceSubmit:
         * Validates the modal form, calculates final totals, and informs the user of successful invoice persistence.
         */
        function handleCreateInvoiceSubmit() {
            const clientSelect = document.getElementById('inv-client-select');
            if (!clientSelect.value) {
                alert('Please select a client account before creating the invoice.');
                clientSelect.focus();
                return;
            }

            const total = document.getElementById('inv-total').textContent;
            if (total === '&#8377;0' || total === '0') {
                alert('Please select at least one line item with a valid quantity.');
                return;
            }

            alert('Tax Invoice successfully created for ' + clientSelect.value + ' with total ' + total + '!\nRecorded in ledger as Pending settlement.');
            
            // Close the modal cleanly using Bootstrap 5 API
            const modalEl = document.getElementById('createInvoiceModal');
            const modalInstance = bootstrap.Modal.getInstance(modalEl);
            if (modalInstance) {
                modalInstance.hide();
            }
        }
    </script>
</asp:Content>
