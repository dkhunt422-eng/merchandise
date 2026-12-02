<%@ Page Title="Invoices | SilverCore" Language="C#" MasterPageFile="~/Admin/AdminMaster.Master" AutoEventWireup="true" CodeBehind="Invoices.aspx.cs" Inherits="merchandise.Admin.Invoices" %>
<%@ Import Namespace="merchandise.Data" %>

<%-- 
    ========================================================================
    SILVERCORE MERCHANT ADMINISTRATION PLATFORM - INVOICES & BILLING
    ========================================================================
    File: Admin/Invoices.aspx
    Purpose: Enterprise billing and GST tax invoice ledger backed by SilverCoreDB.
    VALIDATION STRATEGY:
      - 100% ASP.NET Server-Side Validation Controls ONLY (RequiredFieldValidator,
        CustomValidator, ValidationSummary, asp:Button with ValidationGroup).
      - Zero HTML5 'required' attributes.
    ========================================================================
--%>

<asp:Content ID="HeadContentArea" ContentPlaceHolderID="HeadContent" runat="server">
    <style>
        .toolbar-actions { display: flex; align-items: center; gap: 10px; }
        .date-filter-group { display: flex; align-items: center; gap: 8px; }
        .field-validator { display: block; font-size: 11.5px; color: #dc3545; margin-top: 4px; font-weight: 500; }
        .validation-summary-errors { background: #fff3cd; border: 1px solid #ffc107; border-radius: 6px; padding: 10px 14px; margin-bottom: 14px; font-size: 12.5px; color: #856404; }
        .validation-summary-errors ul { margin: 0; padding-left: 16px; }
    </style>
</asp:Content>

<asp:Content ID="MainContentArea" ContentPlaceHolderID="MainContent" runat="server">

    <!-- SECTION 1: STATS KPI CARDS -->
    <div class="stats-row stats-row-3">
        <div class="stat-card green">
            <div class="stat-label">Total Paid</div>
            <div class="stat-value green">&#8377;<%= SilverCoreRepository.FormatInr(TotalPaidAmount) %></div>
            <div class="stat-sub"><%= PaidCount %> invoice<%= PaidCount == 1 ? "" : "s" %> settled</div>
        </div>

        <div class="stat-card orange">
            <div class="stat-label">Pending</div>
            <div class="stat-value orange">&#8377;<%= SilverCoreRepository.FormatInr(TotalPendingAmount) %></div>
            <div class="stat-sub"><%= PendingCount %> invoice<%= PendingCount == 1 ? "" : "s" %> awaiting settlement</div>
        </div>

        <div class="stat-card red">
            <div class="stat-label">Overdue</div>
            <div class="stat-value red">&#8377;<%= SilverCoreRepository.FormatInr(TotalOverdueAmount) %></div>
            <div class="stat-sub"><%= OverdueCount %> invoice<%= OverdueCount == 1 ? "" : "s" %> overdue (&gt;15 days)</div>
        </div>
    </div>

    <!-- SECTION 2: TABLE CONTAINER & CONTROLS -->
    <div class="data-table-wrap">
        <div class="table-toolbar">
            <div class="search-input-wrap" style="width: 340px;">
                <svg class="search-icon" width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                    <circle cx="11" cy="11" r="8"/><line x1="21" y1="21" x2="16.65" y2="16.65"/>
                </svg>
                <input type="text" id="inv-invoice-search" placeholder="Search by invoice ID, client, or items..." />
            </div>

            <div class="toolbar-actions">
                <select id="invoice-status-filter" class="form-control" style="width: 150px; font-size: 13px;" onchange="filterInvoicesByStatus()">
                    <option value="all">All Statuses</option>
                    <option value="Paid">Paid</option>
                    <option value="Pending">Pending</option>
                    <option value="Overdue">Overdue</option>
                </select>

                <button type="button" class="btn btn-primary" data-bs-toggle="modal" data-bs-target="#createInvoiceModal">
                    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5">
                        <line x1="12" y1="5" x2="12" y2="19"/><line x1="5" y1="12" x2="19" y2="12"/>
                    </svg>
                    + New Invoice
                </button>
            </div>
        </div>

        <div class="date-filter-row">
            <span class="filter-label">Financial Date Range:</span>
            <div class="date-filter-group">
                <input type="date" class="date-input" id="date-from" value="2026-01-01" />
                <span class="filter-label">To</span>
                <input type="date" class="date-input" id="date-to" value="2026-12-31" />
            </div>
            <button type="button" class="btn btn-secondary btn-sm" onclick="applyDateFilter()">Filter Dates</button>
            <button type="button" class="btn btn-icon btn-sm" onclick="resetFilters()" title="Reset search &amp; date filters">Reset</button>
        </div>

        <!-- SECTION 3: INVOICES DATA TABLE -->
        <table class="data-table" id="invoices-table">
            <thead>
                <tr>
                    <th style="width: 120px;">INVOICE ID</th>
                    <th style="width: 180px;">CLIENT</th>
                    <th>ITEMS / DESCRIPTION</th>
                    <th style="width: 110px;">DATE</th>
                    <th style="width: 120px; text-align: right;">AMOUNT</th>
                    <th style="width: 110px; text-align: center;">STATUS</th>
                    <th style="width: 190px; text-align: center;">ACTIONS</th>
                </tr>
            </thead>
            <tbody>
                <% foreach (var inv in InvoiceList) { %>
                <tr data-status="<%= Server.HtmlEncode(inv.Status) %>">
                    <td><span class="cell-link" onclick="openInvoicePreview('<%= Server.HtmlEncode(inv.InvoiceNumber) %>')"><%= Server.HtmlEncode(inv.InvoiceNumber) %></span></td>
                    <td>
                        <div class="cell-primary"><%= Server.HtmlEncode(inv.CustomerName) %></div>
                        <div class="cell-secondary">Client #<%= Server.HtmlEncode(inv.CustomerCode) %> &middot; <%= Server.HtmlEncode(inv.CustomerCity) %></div>
                    </td>
                    <td><%= Server.HtmlEncode(inv.ItemsDescription) %></td>
                    <td><%= inv.InvoiceDate.ToString("yyyy-MM-dd") %></td>
                    <td style="text-align: right;"><span class="cell-amount <%= inv.Status == "Paid" ? "green" : (inv.Status == "Overdue" ? "red" : "orange") %>">&#8377;<%= SilverCoreRepository.FormatInr(inv.TotalAmount) %></span></td>
                    <td style="text-align: center;"><span class="badge <%= inv.BadgeClass %>"><%= Server.HtmlEncode(inv.Status) %></span></td>
                    <td style="text-align: center; white-space: nowrap;">
                        <button type="button" class="btn-download" onclick="openInvoicePreview('<%= Server.HtmlEncode(inv.InvoiceNumber) %>')">
                            <svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                <path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/><polyline points="14 2 14 8 20 8"/>
                            </svg>
                            View / PDF
                        </button>
                        <% if (inv.Status != "Paid") { %>
                        <button type="button" class="btn btn-primary btn-sm" style="margin-left: 4px; padding: 4px 8px; font-size: 11.5px;" onclick="quickMarkInvoicePaid('<%= Server.HtmlEncode(inv.InvoiceNumber) %>')">
                            Mark Paid
                        </button>
                        <% } %>
                    </td>
                </tr>
                <% } %>
            </tbody>
        </table>

        <div class="table-footer" id="invoices-table-footer">
            Showing <%= InvoiceList.Count %> of <%= InvoiceList.Count %> invoices &middot; Financial Year 2026-27 &middot; GST Registered Tax Invoices
        </div>
    </div>

    <!-- ==================================================================== -->
    <!-- SECTION 4: CREATE INVOICE MODAL (100% Pure .NET Validation)          -->
    <!-- ==================================================================== -->
    <div class="modal fade" id="createInvoiceModal" tabindex="-1" aria-labelledby="createInvoiceModalLabel" aria-hidden="true">
        <div class="modal-dialog modal-lg modal-dialog-centered">
            <div class="modal-content">
                <div class="modal-header">
                    <div>
                        <h5 class="modal-title" id="createInvoiceModalLabel">Create New Tax Invoice</h5>
                        <div class="cell-secondary" style="margin-top: 2px;">Generate a GST-compliant bullion invoice with workshop dispatch tracking</div>
                    </div>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>

                <div class="modal-body">
                    <asp:HiddenField ID="hfInvoiceLinesJson" runat="server" ClientIDMode="Static" />

                    <asp:ValidationSummary ID="vsCreateInv" runat="server"
                        ValidationGroup="CreateInvGroup"
                        ShowSummary="true" ShowMessageBox="false"
                        DisplayMode="BulletList"
                        HeaderText="Please fix the following errors:"
                        CssClass="validation-summary-errors" />

                    <div class="form-group">
                        <label class="form-label" for="ddlInvClient">Client / Debtor Account *</label>
                        <asp:DropDownList ID="ddlInvClient" runat="server" ClientIDMode="Static" CssClass="form-control" />
                        <asp:RequiredFieldValidator ID="rfvInvClient" runat="server"
                            ControlToValidate="ddlInvClient" InitialValue=""
                            ValidationGroup="CreateInvGroup"
                            ErrorMessage="Please select a Client / Debtor account."
                            Text="&#9888; Client account is required."
                            CssClass="field-validator" Display="Dynamic" />
                    </div>

                    <div class="form-group">
                        <label class="form-label">Items &amp; Description *</label>
                        <div class="invoice-line-items">
                            <div class="line-item-row" style="margin-bottom: 4px;">
                                <span class="col-label">Item / Purity Specification</span>
                                <span class="col-label" style="text-align: center;">Qty</span>
                                <span class="col-label" style="text-align: right;">Subtotal</span>
                                <span></span>
                            </div>

                            <div id="line-items-container">
                                <div class="line-item-row" id="line-1">
                                    <select class="form-control line-item-select" onchange="calcInvoiceLine(1)">
                                        <option value="">Select item...</option>
                                        <% foreach (var item in CatalogItems) { %>
                                        <option value="<%= item.PricePerUnit %>" data-id="<%= item.ItemId %>" data-name="<%= Server.HtmlEncode(item.ItemName) %>"><%= Server.HtmlEncode(item.ItemName) %> &mdash; <%= Server.HtmlEncode(item.Purity) %> (&#8377;<%= SilverCoreRepository.FormatInr(item.PricePerUnit) %>)</option>
                                        <% } %>
                                    </select>
                                    <input type="number" class="form-control line-item-qty" id="qty-1" min="1" value="1" onchange="calcInvoiceLine(1)" />
                                    <input type="text" class="form-control" id="sub-1" placeholder="&#8377;0" readonly style="text-align: right;" />
                                    <button type="button" class="remove-line-btn" style="visibility:hidden;" title="Cannot remove primary line">&times;</button>
                                </div>
                            </div>

                            <button type="button" class="add-line-btn" id="add-line-btn">
                                <svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5">
                                    <line x1="12" y1="5" x2="12" y2="19"/><line x1="5" y1="12" x2="19" y2="12"/>
                                </svg>
                                + Add Line Item
                            </button>
                        </div>

                        <%-- Pure .NET CustomValidator validating that at least one line item was selected --%>
                        <asp:CustomValidator ID="cvInvLines" runat="server"
                            ValidationGroup="CreateInvGroup"
                            ClientValidationFunction="validateInvoiceLinesClient"
                            OnServerValidate="ValidateInvoiceLines"
                            ErrorMessage="Please select at least one line item with quantity &gt; 0."
                            Text="&#9888; Please select at least one line item."
                            CssClass="field-validator" Display="Dynamic" />
                    </div>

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

                    <div class="form-row form-row-2 mt-16">
                        <div class="form-group">
                            <label class="form-label" for="txtInvDate">Invoice Date *</label>
                            <asp:TextBox ID="txtInvDate" runat="server" ClientIDMode="Static" TextMode="Date" CssClass="form-control" />
                            <asp:RequiredFieldValidator ID="rfvInvDate" runat="server"
                                ControlToValidate="txtInvDate"
                                ValidationGroup="CreateInvGroup"
                                ErrorMessage="Invoice Date is required."
                                Text="&#9888; Invoice Date is required."
                                CssClass="field-validator" Display="Dynamic" />
                        </div>
                        <div class="form-group">
                            <label class="form-label" for="ddlInvTerms">Payment Terms</label>
                            <asp:DropDownList ID="ddlInvTerms" runat="server" ClientIDMode="Static" CssClass="form-control">
                                <asp:ListItem Value="Immediate">Immediate / RTGS Settlement</asp:ListItem>
                                <asp:ListItem Value="Net 15">Net 15 Days</asp:ListItem>
                                <asp:ListItem Value="Net 30" Selected="True">Net 30 Days</asp:ListItem>
                                <asp:ListItem Value="Advance">100% Advance Payment</asp:ListItem>
                            </asp:DropDownList>
                        </div>
                    </div>

                    <div class="form-group">
                        <label class="form-label" for="txtInvNotes">Notes &amp; Internal Instructions (Optional)</label>
                        <asp:TextBox ID="txtInvNotes" runat="server" ClientIDMode="Static" TextMode="MultiLine" Rows="2" CssClass="form-control" placeholder="e.g., Transit vault insurance covered under SilverCore Logistics Policy #VLT-881..." />
                    </div>

                    <div class="workshop-section">
                        <div class="workshop-label">Workshop &amp; Fulfillment Dispatch Specifications</div>
                        <div class="form-row form-row-3">
                            <div class="form-group">
                                <label class="form-label" for="txtInvAssayCenter">Assay / Hallmarking Center</label>
                                <asp:TextBox ID="txtInvAssayCenter" runat="server" ClientIDMode="Static" CssClass="form-control" Text="BIS Center Unit 4, SEEPZ" />
                            </div>
                            <div class="form-group">
                                <label class="form-label" for="txtInvArtisanRef">Artisan Reference</label>
                                <asp:TextBox ID="txtInvArtisanRef" runat="server" ClientIDMode="Static" CssClass="form-control" Text="Master Silversmith Unit B" />
                            </div>
                            <div class="form-group">
                                <label class="form-label" for="txtInvDispatchVault">Dispatch Vault</label>
                                <asp:TextBox ID="txtInvDispatchVault" runat="server" ClientIDMode="Static" CssClass="form-control" Text="Vault #2 (Bullion Lock)" />
                            </div>
                        </div>
                    </div>
                </div>

                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancel</button>
                    <asp:Button ID="btnCreateInvoice" runat="server"
                        Text="Create Invoice"
                        CssClass="btn btn-primary"
                        ValidationGroup="CreateInvGroup"
                        CausesValidation="true"
                        OnClick="btnCreateInvoice_Click" />
                </div>
            </div>
        </div>
    </div>

    <!-- ==================================================================== -->
    <!-- SECTION 5: DIGITAL TAX INVOICE PREVIEW & PRINT MODAL                 -->
    <!-- ==================================================================== -->
    <div class="modal fade" id="invoicePreviewModal" tabindex="-1" aria-labelledby="invoicePreviewModalLabel" aria-hidden="true">
        <div class="modal-dialog modal-lg modal-dialog-centered">
            <div class="modal-content">
                <div class="modal-header">
                    <div>
                        <h5 class="modal-title" id="invoicePreviewModalLabel">
                            Tax Invoice &mdash; <span id="prev-inv-num">INV-1001</span>
                            <span id="prev-inv-badge" class="badge badge-success" style="margin-left: 8px;">Paid</span>
                        </h5>
                        <div class="cell-secondary">SilverCore Technologies Pvt. Ltd. &bull; GSTIN: 27AABCS1429B1Z5</div>
                    </div>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>

                <div class="modal-body">
                    <asp:HiddenField ID="hfPreviewInvoiceNumber" runat="server" ClientIDMode="Static" />

                    <div class="customer-meta-grid" style="grid-template-columns: repeat(4, 1fr); margin-bottom: 18px;">
                        <div class="meta-item"><label>CLIENT ENTITY</label><span id="prev-client">-</span></div>
                        <div class="meta-item"><label>CLIENT CODE / CITY</label><span id="prev-client-meta">-</span></div>
                        <div class="meta-item"><label>INVOICE DATE</label><span id="prev-date">-</span></div>
                        <div class="meta-item"><label>DUE DATE / TERMS</label><span id="prev-due">-</span></div>
                    </div>

                    <div class="data-table-wrap" style="border: 1px solid var(--border); margin-bottom: 16px;">
                        <table class="data-table" style="font-size: 13px;">
                            <thead>
                                <tr>
                                    <th>ITEM / SPECIFICATION</th>
                                    <th style="text-align: right;">QTY</th>
                                    <th style="text-align: right;">UNIT RATE</th>
                                    <th style="text-align: right;">LINE TOTAL</th>
                                </tr>
                            </thead>
                            <tbody id="prev-items-tbody"></tbody>
                        </table>
                    </div>

                    <div class="invoice-totals">
                        <div class="totals-row"><span>Taxable Subtotal:</span><strong id="prev-subtotal">&#8377;0</strong></div>
                        <div class="totals-row"><span>Bullion GST (3%):</span><strong id="prev-gst">&#8377;0</strong></div>
                        <div class="totals-row total"><span>Grand Total:</span><span id="prev-total">&#8377;0</span></div>
                    </div>

                    <div class="workshop-section" style="margin-top: 14px;">
                        <div class="workshop-label">Hallmarking &amp; Vault Dispatch Record</div>
                        <div style="font-size: 12.5px; color: var(--text-secondary);" id="prev-workshop-info"></div>
                        <div style="font-size: 12px; color: var(--text-muted); margin-top: 4px;" id="prev-notes"></div>
                    </div>
                </div>

                <div class="modal-footer" style="justify-content: space-between;">
                    <div>
                        <asp:Button ID="btnMarkInvoicePaid" runat="server" Text="Mark as Paid" CssClass="btn btn-primary btn-sm" CausesValidation="false" OnClick="btnMarkInvoicePaid_Click" />
                    </div>
                    <div style="display: flex; gap: 8px;">
                        <button type="button" class="btn btn-secondary" onclick="window.print()">Print / Save PDF</button>
                        <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Close</button>
                    </div>
                </div>
            </div>
        </div>
    </div>

</asp:Content>

<asp:Content ID="ScriptsContentArea" ContentPlaceHolderID="ScriptsContent" runat="server">
    <script>
        const INVOICES_DATA = <%= InvoicesJson %>;

        // Provide live catalog options for dynamic "+ Add Line Item" rows in silvercore.js
        window.INVOICE_CATALOG_OPTIONS = `
            <option value="">Select item...</option>
            <% foreach (var item in CatalogItems) { %>
            <option value="<%= item.PricePerUnit %>" data-id="<%= item.ItemId %>" data-name="<%= Server.HtmlEncode(item.ItemName) %>"><%= Server.HtmlEncode(item.ItemName) %> &mdash; <%= Server.HtmlEncode(item.Purity) %> (&#8377;<%= SilverCoreRepository.FormatInr(item.PricePerUnit) %>)</option>
            <% } %>
        `;

        // ASP.NET CustomValidator client-side callback (triggered automatically by WebUIValidation.js)
        function validateInvoiceLinesClient(source, args) {
            if (typeof calcInvoiceTotals === 'function') calcInvoiceTotals();
            const val = document.getElementById('hfInvoiceLinesJson').value;
            try {
                const parsed = JSON.parse(val || '[]');
                args.IsValid = Array.isArray(parsed) && parsed.length > 0;
            } catch (e) {
                args.IsValid = false;
            }
        }

        function quickMarkInvoicePaid(invoiceNumber) {
            document.getElementById('hfPreviewInvoiceNumber').value = invoiceNumber;
            const btn = document.getElementById('<%= btnMarkInvoicePaid.ClientID %>');
            if (btn) btn.click();
        }

        function openInvoicePreview(invoiceId) {
            const d = INVOICES_DATA[invoiceId];
            if (!d) return;

            document.getElementById('hfPreviewInvoiceNumber').value = d.invoiceNumber;
            document.getElementById('prev-inv-num').textContent = d.invoiceNumber;

            const badge = document.getElementById('prev-inv-badge');
            badge.textContent = d.status;
            badge.className = 'badge ' + (d.status === 'Paid' ? 'badge-success' : (d.status === 'Overdue' ? 'badge-danger' : 'badge-warning'));

            const markPaidBtn = document.getElementById('<%= btnMarkInvoicePaid.ClientID %>');
            if (markPaidBtn) {
                markPaidBtn.style.display = (d.status === 'Paid') ? 'none' : 'inline-block';
            }

            document.getElementById('prev-client').textContent = d.customerName;
            document.getElementById('prev-client-meta').textContent = d.customerCode + ' \u00B7 ' + d.customerCity;
            document.getElementById('prev-date').textContent = d.invoiceDate;
            document.getElementById('prev-due').textContent = d.dueDate + ' (' + d.paymentTerms + ')';

            const tbody = document.getElementById('prev-items-tbody');
            tbody.innerHTML = '';
            (d.items || []).forEach(function (itm) {
                const tr = document.createElement('tr');
                tr.innerHTML = `
                    <td class="cell-primary">${itm.description}</td>
                    <td style="text-align:right;">${itm.qty}</td>
                    <td style="text-align:right;">&#8377;${Math.round(itm.unitPrice).toLocaleString('en-IN')}</td>
                    <td style="text-align:right;font-weight:600;">&#8377;${Math.round(itm.lineTotal).toLocaleString('en-IN')}</td>
                `;
                tbody.appendChild(tr);
            });

            document.getElementById('prev-subtotal').innerHTML = '&#8377;' + Math.round(d.subTotal).toLocaleString('en-IN');
            document.getElementById('prev-gst').innerHTML = '&#8377;' + Math.round(d.gstAmount).toLocaleString('en-IN');
            document.getElementById('prev-total').innerHTML = '&#8377;' + Math.round(d.totalAmount).toLocaleString('en-IN');
            document.getElementById('prev-workshop-info').textContent = `Assay: ${d.assayCenter} | Artisan: ${d.artisanRef} | Vault: ${d.dispatchVault}`;
            document.getElementById('prev-notes').textContent = d.notes ? ('Notes: ' + d.notes) : '';

            bootstrap.Modal.getOrCreateInstance(document.getElementById('invoicePreviewModal')).show();
        }

        function filterInvoicesByStatus() {
            const selectedStatus = document.getElementById('invoice-status-filter').value;
            const rows = document.querySelectorAll('#invoices-table tbody tr');
            rows.forEach(function (row) {
                const status = row.getAttribute('data-status');
                row.style.display = (selectedStatus === 'all' || status === selectedStatus) ? '' : 'none';
            });
        }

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
                row.style.display = (rowDate >= fromDate && rowDate <= toDate) ? '' : 'none';
            });
        }

        function resetFilters() {
            document.getElementById('inv-invoice-search').value = '';
            document.getElementById('invoice-status-filter').value = 'all';
            document.getElementById('date-from').value = '2026-01-01';
            document.getElementById('date-to').value = '2026-12-31';
            document.querySelectorAll('#invoices-table tbody tr').forEach(r => r.style.display = '');
        }
    </script>
</asp:Content>
