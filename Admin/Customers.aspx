<%@ Page Title="Customers | SilverCore" Language="C#" MasterPageFile="~/Admin/AdminMaster.Master" AutoEventWireup="true" CodeBehind="Customers.aspx.cs" Inherits="merchandise.Admin.Customers" %>
<%@ Import Namespace="merchandise.Data" %>

<%--
    VALIDATION STRATEGY &mdash; Customers.aspx
    All form validation uses ASP.NET server-side validation controls ONLY.
    Zero HTML5 'required' attributes. Zero JavaScript validation.
--%>

<asp:Content ID="HeadContentArea" ContentPlaceHolderID="HeadContent" runat="server">
    <style>
        .field-validator { display: block; font-size: 11.5px; color: #dc3545; margin-top: 4px; font-weight: 500; }
        .validation-summary-errors { background: #fff3cd; border: 1px solid #ffc107; border-radius: 6px; padding: 10px 14px; margin-bottom: 14px; font-size: 12.5px; color: #856404; }
        .validation-summary-errors ul { margin: 0; padding-left: 16px; }
    </style>
</asp:Content>

<asp:Content ID="MainContentArea" ContentPlaceHolderID="MainContent" runat="server">

    <!-- SECTION: KPI STATS ROW -->
    <div class="stats-row">
        <div class="stat-card blue">
            <div class="stat-icon"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/><path d="M23 21v-2a4 4 0 0 0-3-3.87"/><path d="M16 3.13a4 4 0 0 1 0 7.75"/></svg></div>
            <div class="stat-label">TOTAL CLIENTS</div>
            <div class="stat-value blue"><%= TotalClients %></div>
            <div class="stat-sub">Verified institutional accounts</div>
        </div>

        <div class="stat-card purple">
            <div class="stat-icon"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M12 3v18M3 7l9-4 9 4M3 7l3 9a3 3 0 0 0 6 0L9 7M15 7l3 9a3 3 0 0 0 6 0l-3-9"/></svg></div>
            <div class="stat-label">WITH BALANCE</div>
            <div class="stat-value purple"><%= ClientsWithBalance %></div>
            <div class="stat-sub">Active credit accounts</div>
        </div>

        <div class="stat-card orange">
            <div class="stat-icon"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="10"/><path d="M16 8h-6a2 2 0 1 0 0 4h4a2 2 0 1 1 0 4H8M12 6v2M12 16v2"/></svg></div>
            <div class="stat-label">OUTSTANDING</div>
            <div class="stat-value orange">&#8377;<%= TotalOutstandingCompact %></div>
            <div class="stat-sub">Pending accounts receivable</div>
        </div>

        <div class="stat-card green">
            <div class="stat-icon"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M21 16V8a2 2 0 0 0-1-1.73l-7-4a2 2 0 0 0-2 0l-7 4A2 2 0 0 0 3 8v8a2 2 0 0 0 1 1.73l7 4a2 2 0 0 0 2 0l7-4A2 2 0 0 0 21 16z"/><polyline points="3.27 6.96 12 12.01 20.73 6.96"/><line x1="12" y1="22.08" x2="12" y2="12"/></svg></div>
            <div class="stat-label">TOTAL VOLUME</div>
            <div class="stat-value green"><%= TotalVolumeKg.ToString("N0") %> kg</div>
            <div class="stat-sub">Fine silver traded lifetime</div>
        </div>
    </div>

    <!-- SECTION: DATA TABLE CONTAINER & TOOLBAR -->
    <div class="data-table-wrap">
        <div class="table-toolbar">
            <div class="search-input-wrap" style="width: 320px;">
                <span class="search-icon"><svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="11" cy="11" r="8"/><line x1="21" y1="21" x2="16.65" y2="16.65"/></svg></span>
                <input type="text" id="cust-search" placeholder="Search customer, contact person, city, code..." />
            </div>

            <div style="display: flex; gap: 10px; align-items: center;">
                <button type="button" class="btn btn-primary" data-bs-toggle="modal" data-bs-target="#addCustomerModal">
                    + Add Customer
                </button>
            </div>
        </div>

        <div class="date-filter-row">
            <span class="filter-label">Onboarding Range:</span>
            <input type="date" id="cust-date-from" class="form-control" style="width: 160px;" value="2026-01-01" />
            <span class="filter-label" style="font-weight: 400; text-transform: lowercase;">to</span>
            <input type="date" id="cust-date-to" class="form-control" style="width: 160px;" value="2026-12-31" />
            <button type="button" class="btn btn-secondary btn-sm" onclick="filterCustomersByDate()">Filter</button>
            <button type="button" class="btn btn-icon btn-sm" onclick="resetCustomerFilters()" title="Reset filters">&#8634; Reset</button>
        </div>

        <table class="data-table" id="customers-table">
            <thead>
                <tr>
                    <th>CUSTOMER</th>
                    <th>CONTACT</th>
                    <th>CITY</th>
                    <th>PHONE</th>
                    <th>VOLUME (KG)</th>
                    <th>OUTSTANDING</th>
                    <th style="text-align: right;">ACTION</th>
                </tr>
            </thead>
            <tbody>
                <% foreach (var c in CustomerList) { %>
                <tr data-date="<%= c.CreatedAt.ToString("yyyy-MM-dd") %>">
                    <td>
                        <div class="avatar-cell">
                            <div class="avatar-init <%= Server.HtmlEncode(c.AvatarColorClass) %>"><%= Server.HtmlEncode(c.AvatarInitial) %></div>
                            <div>
                                <div class="cell-primary"><%= Server.HtmlEncode(c.CompanyName) %></div>
                                <div class="cell-secondary"><%= Server.HtmlEncode(c.CustomerCode) %></div>
                            </div>
                        </div>
                    </td>
                    <td><%= Server.HtmlEncode(c.ContactPerson) %></td>
                    <td><%= Server.HtmlEncode(c.City) %></td>
                    <td><%= Server.HtmlEncode(c.Phone) %></td>
                    <td><%= c.TotalVolumeKg.ToString("0.0") %></td>
                    <td>
                        <% if (c.OutstandingBalance > 0) { %>
                            <span class="cell-amount red">&#8377;<%= SilverCoreRepository.FormatInr(c.OutstandingBalance) %></span>
                        <% } else { %>
                            <span class="cell-amount green">Nil</span>
                        <% } %>
                    </td>
                    <td style="text-align: right;">
                        <button type="button" class="btn btn-secondary btn-sm" onclick="openCustomerDetail('<%= Server.HtmlEncode(c.CustomerCode) %>')">
                            View &rarr;
                        </button>
                    </td>
                </tr>
                <% } %>
            </tbody>
        </table>

        <div class="table-footer" id="cust-table-footer">
            Showing <%= CustomerList.Count %> clients
        </div>
    </div>

    <!-- ========================================================================== -->
    <!-- MODAL 1: ADD CUSTOMER MODAL (Pure .NET Validation)                         -->
    <!-- ========================================================================== -->
    <div class="modal fade" id="addCustomerModal" tabindex="-1" aria-labelledby="addCustomerModalLabel" aria-hidden="true">
        <div class="modal-dialog modal-lg modal-dialog-centered">
            <div class="modal-content">
                <div class="modal-header">
                    <h5 class="modal-title" id="addCustomerModalLabel">Add New Customer Account</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>

                <div class="modal-body">
                    <asp:ValidationSummary ID="vsAddCust" runat="server"
                        ValidationGroup="AddCustGroup"
                        ShowSummary="true" ShowMessageBox="false"
                        DisplayMode="BulletList"
                        HeaderText="Please fix the following errors:"
                        CssClass="validation-summary-errors" />

                    <div class="form-row form-row-2">
                        <div class="form-group">
                            <label class="form-label" for="txtAddCustCompany">Company Name *</label>
                            <asp:TextBox ID="txtAddCustCompany" runat="server" CssClass="form-control" placeholder="e.g. Acme Bullion &amp; Jewels Pvt Ltd" />
                            <asp:RequiredFieldValidator ID="rfvAddCustCompany" runat="server"
                                ControlToValidate="txtAddCustCompany" ValidationGroup="AddCustGroup"
                                ErrorMessage="Company Name is required." Text="&#9888; Company Name is required."
                                CssClass="field-validator" Display="Dynamic" />
                        </div>
                        <div class="form-group">
                            <label class="form-label" for="txtAddCustContact">Contact Person *</label>
                            <asp:TextBox ID="txtAddCustContact" runat="server" CssClass="form-control" placeholder="e.g. Ramesh Patel" />
                            <asp:RequiredFieldValidator ID="rfvAddCustContact" runat="server"
                                ControlToValidate="txtAddCustContact" ValidationGroup="AddCustGroup"
                                ErrorMessage="Contact Person name is required." Text="&#9888; Contact Person is required."
                                CssClass="field-validator" Display="Dynamic" />
                        </div>
                    </div>

                    <div class="form-row form-row-3">
                        <div class="form-group">
                            <label class="form-label" for="txtAddCustCity">City *</label>
                            <asp:TextBox ID="txtAddCustCity" runat="server" CssClass="form-control" placeholder="e.g. Mumbai" />
                            <asp:RequiredFieldValidator ID="rfvAddCustCity" runat="server"
                                ControlToValidate="txtAddCustCity" ValidationGroup="AddCustGroup"
                                ErrorMessage="City is required." Text="&#9888; City is required."
                                CssClass="field-validator" Display="Dynamic" />
                        </div>
                        <div class="form-group">
                            <label class="form-label" for="txtAddCustPhone">Phone Number *</label>
                            <asp:TextBox ID="txtAddCustPhone" runat="server" CssClass="form-control" placeholder="+91 98XXX XXXXX" />
                            <asp:RequiredFieldValidator ID="rfvAddCustPhone" runat="server"
                                ControlToValidate="txtAddCustPhone" ValidationGroup="AddCustGroup"
                                ErrorMessage="Phone number is required." Text="&#9888; Phone is required."
                                CssClass="field-validator" Display="Dynamic" />
                            <asp:RegularExpressionValidator ID="revAddCustPhone" runat="server"
                                ControlToValidate="txtAddCustPhone" ValidationGroup="AddCustGroup"
                                ValidationExpression="^[+]?[0-9\s\-()]{7,20}$"
                                ErrorMessage="Enter a valid phone number." Text="&#9888; Enter a valid phone number."
                                CssClass="field-validator" Display="Dynamic" />
                        </div>
                        <div class="form-group">
                            <label class="form-label" for="txtAddCustEmail">Email Address *</label>
                            <asp:TextBox ID="txtAddCustEmail" runat="server" TextMode="Email" CssClass="form-control" placeholder="contact@company.com" />
                            <asp:RequiredFieldValidator ID="rfvAddCustEmail" runat="server"
                                ControlToValidate="txtAddCustEmail" ValidationGroup="AddCustGroup"
                                ErrorMessage="Email address is required." Text="&#9888; Email is required."
                                CssClass="field-validator" Display="Dynamic" />
                            <asp:RegularExpressionValidator ID="revAddCustEmail" runat="server"
                                ControlToValidate="txtAddCustEmail" ValidationGroup="AddCustGroup"
                                ValidationExpression="^[a-zA-Z0-9._%+\-]+@[a-zA-Z0-9.\-]+\.[a-zA-Z]{2,}$"
                                ErrorMessage="Enter a valid email address." Text="&#9888; Enter a valid email address."
                                CssClass="field-validator" Display="Dynamic" />
                        </div>
                    </div>

                    <div class="form-row form-row-2">
                        <div class="form-group">
                            <label class="form-label" for="txtAddCustOutstanding">Outstanding Balance (&#8377;)</label>
                            <asp:TextBox ID="txtAddCustOutstanding" runat="server" CssClass="form-control" Text="0" />
                            <asp:RangeValidator ID="rvAddCustOut" runat="server"
                                ControlToValidate="txtAddCustOutstanding" ValidationGroup="AddCustGroup"
                                Type="Double" MinimumValue="0" MaximumValue="100000000"
                                ErrorMessage="Outstanding balance must be 0 or greater." Text="&#9888; Must be &ge; 0."
                                CssClass="field-validator" Display="Dynamic" />
                        </div>
                        <div class="form-group">
                            <label class="form-label" for="txtAddCustVolume">Total Volume (KG)</label>
                            <asp:TextBox ID="txtAddCustVolume" runat="server" CssClass="form-control" Text="0.0" />
                            <asp:RangeValidator ID="rvAddCustVol" runat="server"
                                ControlToValidate="txtAddCustVolume" ValidationGroup="AddCustGroup"
                                Type="Double" MinimumValue="0" MaximumValue="1000000"
                                ErrorMessage="Total Volume must be 0 or greater." Text="&#9888; Must be &ge; 0."
                                CssClass="field-validator" Display="Dynamic" />
                        </div>
                    </div>

                    <div class="workshop-section">
                        <div class="workshop-label">WORKSHOP &amp; ASSIGNMENT DETAILS</div>
                        <div class="form-row form-row-2">
                            <div class="form-group">
                                <label class="form-label" for="ddlAddCustWorkshop">Assigned Workshop / Facility</label>
                                <asp:DropDownList ID="ddlAddCustWorkshop" runat="server" CssClass="form-control">
                                    <asp:ListItem Value="Zaveri Hall 1">Central Refinery Workshop (Unit A)</asp:ListItem>
                                    <asp:ListItem Value="Casting Floor B">Precision Casting &amp; Stamping (Unit B)</asp:ListItem>
                                    <asp:ListItem Value="Artisan Guild C">Artisan Handcraft Guild (Unit C)</asp:ListItem>
                                    <asp:ListItem Value="Hallmark Vault">Security Vault &amp; Assay Section</asp:ListItem>
                                </asp:DropDownList>
                            </div>
                            <div class="form-group">
                                <label class="form-label" for="txtAddCustSupervisor">Workshop Supervisor</label>
                                <asp:TextBox ID="txtAddCustSupervisor" runat="server" CssClass="form-control" placeholder="e.g. Ramesh Nair (Operations)" />
                            </div>
                        </div>
                    </div>
                </div>

                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancel</button>
                    <asp:Button ID="btnAddCust" runat="server"
                        Text="Add Customer" CssClass="btn btn-primary"
                        ValidationGroup="AddCustGroup" CausesValidation="true"
                        OnClick="btnAddCust_Click" />
                </div>
            </div>
        </div>
    </div>

    <!-- ========================================================================== -->
    <!-- MODAL 2: DYNAMIC CUSTOMER DETAIL MODAL                                     -->
    <!-- ========================================================================== -->
    <div class="modal fade" id="customerDetailModal" tabindex="-1" aria-labelledby="customerDetailModalLabel" aria-hidden="true">
        <div class="modal-dialog modal-xl modal-dialog-centered">
            <div class="modal-content">
                <div class="modal-header">
                    <div class="customer-detail-header" style="margin-bottom: 0; padding-bottom: 0; border-bottom: none; width: 100%;">
                        <div id="det-avatar" class="avatar-init purple" style="width: 46px; height: 46px; font-size: 18px;">P</div>
                        <div style="flex: 1;">
                            <div style="display: flex; align-items: center; justify-content: space-between;">
                                <div>
                                    <h4 class="modal-title" id="det-company" style="font-size: 18px; margin-bottom: 2px;">Priya Ornaments Pvt Ltd</h4>
                                    <div id="det-sub" style="font-size: 12.5px; color: var(--text-secondary);">Mumbai &middot; Client Code: C-1021</div>
                                </div>
                                <div style="display: flex; gap: 8px; align-items: center;">
                                    <button type="button" class="btn-download" onclick="downloadCustomerStatement()">
                                        <svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" style="vertical-align:middle;margin-right:4px;"><path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/><polyline points="14 2 14 8 20 8"/></svg> Download Statement
                                    </button>
                                    <button type="button" class="btn btn-secondary btn-sm" onclick="openEditCustomerFromDetail()">
                                        <svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" style="vertical-align:middle;margin-right:4px;"><path d="M11 4H4a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2v-7"/><path d="M18.5 2.5a2.121 2.121 0 0 1 3 3L12 15l-4 1 1-4 9.5-9.5z"/></svg> Edit
                                    </button>
                                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close" style="margin-left: 6px;"></button>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>

                <div class="modal-body">
                    <div class="customer-meta-grid">
                        <div class="meta-item"><label>CONTACT PERSON</label><span id="det-contact">-</span></div>
                        <div class="meta-item"><label>PHONE</label><span id="det-phone">-</span></div>
                        <div class="meta-item"><label>EMAIL</label><span id="det-email">-</span></div>
                        <div class="meta-item"><label>TOTAL VOLUME</label><span id="det-volume">-</span></div>
                        <div class="meta-item"><label>OUTSTANDING</label><span id="det-outstanding" class="red">-</span></div>
                    </div>

                    <div style="margin-top: 24px;">
                        <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 12px;">
                            <div>
                                <h5 style="font-size: 14px; font-weight: 700; margin: 0; color: var(--text-primary);">Order History</h5>
                                <div style="font-size: 11.5px; color: var(--text-secondary); margin-top: 2px;">Past bullion dispatches and invoice settlement records</div>
                            </div>
                            <div style="display: flex; gap: 8px; align-items: center;">
                                <div class="search-input-wrap" style="width: 220px;">
                                    <span class="search-icon"><svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="11" cy="11" r="8"/><line x1="21" y1="21" x2="16.65" y2="16.65"/></svg></span>
                                    <input type="text" id="det-order-search" placeholder="Search order ID or item..." onkeyup="filterDetailOrders()" style="font-size: 12px; padding-top: 5px; padding-bottom: 5px;" />
                                </div>
                            </div>
                        </div>

                        <div class="data-table-wrap" style="border: 1px solid var(--border);">
                            <table class="data-table" id="det-orders-table">
                                <thead>
                                    <tr>
                                        <th>ORDER ID</th>
                                        <th>DATE</th>
                                        <th>ITEMS / DESCRIPTION</th>
                                        <th>TOTAL AMOUNT</th>
                                        <th>FULFILLMENT</th>
                                        <th>PAYMENT</th>
                                    </tr>
                                </thead>
                                <tbody id="det-orders-tbody"></tbody>
                            </table>
                            <div class="table-footer" style="display: flex; justify-content: space-between; align-items: center; font-weight: 600;">
                                <span id="det-orders-count">0 orders</span>
                                <span id="det-orders-total">Total: &#8377;0</span>
                            </div>
                        </div>
                    </div>
                </div>

                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Close</button>
                </div>
            </div>
        </div>
    </div>

    <!-- ========================================================================== -->
    <!-- MODAL 3: EDIT CUSTOMER MODAL (Pure .NET Validation)                        -->
    <!-- ========================================================================== -->
    <div class="modal fade" id="editCustomerModal" tabindex="-1" aria-labelledby="editCustomerModalLabel" aria-hidden="true">
        <div class="modal-dialog modal-lg modal-dialog-centered">
            <div class="modal-content">
                <div class="modal-header">
                    <h5 class="modal-title" id="editCustomerModalLabel">Edit Customer Account &mdash; <span id="edit-cust-code-lbl">C-1021</span></h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>

                <div class="modal-body">
                    <asp:HiddenField ID="hfEditCustCode" runat="server" ClientIDMode="Static" />

                    <asp:ValidationSummary ID="vsEditCust" runat="server"
                        ValidationGroup="EditCustGroup"
                        ShowSummary="true" ShowMessageBox="false"
                        DisplayMode="BulletList"
                        HeaderText="Please fix the following errors:"
                        CssClass="validation-summary-errors" />

                    <div class="form-row form-row-2">
                        <div class="form-group">
                            <label class="form-label" for="txtEditCustCompany">Company Name *</label>
                            <asp:TextBox ID="txtEditCustCompany" runat="server" ClientIDMode="Static" CssClass="form-control" />
                            <asp:RequiredFieldValidator ID="rfvEditCustCompany" runat="server"
                                ControlToValidate="txtEditCustCompany" ValidationGroup="EditCustGroup"
                                ErrorMessage="Company Name is required." Text="&#9888; Company Name is required."
                                CssClass="field-validator" Display="Dynamic" />
                        </div>
                        <div class="form-group">
                            <label class="form-label" for="txtEditCustContact">Contact Person *</label>
                            <asp:TextBox ID="txtEditCustContact" runat="server" ClientIDMode="Static" CssClass="form-control" />
                            <asp:RequiredFieldValidator ID="rfvEditCustContact" runat="server"
                                ControlToValidate="txtEditCustContact" ValidationGroup="EditCustGroup"
                                ErrorMessage="Contact Person is required." Text="&#9888; Contact Person is required."
                                CssClass="field-validator" Display="Dynamic" />
                        </div>
                    </div>

                    <div class="form-row form-row-3">
                        <div class="form-group">
                            <label class="form-label" for="txtEditCustCity">City *</label>
                            <asp:TextBox ID="txtEditCustCity" runat="server" ClientIDMode="Static" CssClass="form-control" />
                            <asp:RequiredFieldValidator ID="rfvEditCustCity" runat="server"
                                ControlToValidate="txtEditCustCity" ValidationGroup="EditCustGroup"
                                ErrorMessage="City is required." Text="&#9888; City is required."
                                CssClass="field-validator" Display="Dynamic" />
                        </div>
                        <div class="form-group">
                            <label class="form-label" for="txtEditCustPhone">Phone *</label>
                            <asp:TextBox ID="txtEditCustPhone" runat="server" ClientIDMode="Static" CssClass="form-control" />
                            <asp:RequiredFieldValidator ID="rfvEditCustPhone" runat="server"
                                ControlToValidate="txtEditCustPhone" ValidationGroup="EditCustGroup"
                                ErrorMessage="Phone is required." Text="&#9888; Phone is required."
                                CssClass="field-validator" Display="Dynamic" />
                            <asp:RegularExpressionValidator ID="revEditCustPhone" runat="server"
                                ControlToValidate="txtEditCustPhone" ValidationGroup="EditCustGroup"
                                ValidationExpression="^[+]?[0-9\s\-()]{7,20}$"
                                ErrorMessage="Enter a valid phone number." Text="&#9888; Enter a valid phone number."
                                CssClass="field-validator" Display="Dynamic" />
                        </div>
                        <div class="form-group">
                            <label class="form-label" for="txtEditCustEmail">Email *</label>
                            <asp:TextBox ID="txtEditCustEmail" runat="server" ClientIDMode="Static" TextMode="Email" CssClass="form-control" />
                            <asp:RequiredFieldValidator ID="rfvEditCustEmail" runat="server"
                                ControlToValidate="txtEditCustEmail" ValidationGroup="EditCustGroup"
                                ErrorMessage="Email is required." Text="&#9888; Email is required."
                                CssClass="field-validator" Display="Dynamic" />
                            <asp:RegularExpressionValidator ID="revEditCustEmail" runat="server"
                                ControlToValidate="txtEditCustEmail" ValidationGroup="EditCustGroup"
                                ValidationExpression="^[a-zA-Z0-9._%+\-]+@[a-zA-Z0-9.\-]+\.[a-zA-Z]{2,}$"
                                ErrorMessage="Enter a valid email address." Text="&#9888; Enter a valid email address."
                                CssClass="field-validator" Display="Dynamic" />
                        </div>
                    </div>

                    <div class="form-row form-row-3">
                        <div class="form-group">
                            <label class="form-label" for="txtEditCustOutstanding">Outstanding Balance (&#8377;)</label>
                            <asp:TextBox ID="txtEditCustOutstanding" runat="server" ClientIDMode="Static" CssClass="form-control" />
                            <asp:RangeValidator ID="rvEditCustOut" runat="server"
                                ControlToValidate="txtEditCustOutstanding" ValidationGroup="EditCustGroup"
                                Type="Double" MinimumValue="0" MaximumValue="100000000"
                                ErrorMessage="Balance must be 0 or greater." Text="&#9888; Must be &ge; 0."
                                CssClass="field-validator" Display="Dynamic" />
                        </div>
                        <div class="form-group">
                            <label class="form-label" for="ddlEditCustWorkshop">Assigned Workshop</label>
                            <asp:DropDownList ID="ddlEditCustWorkshop" runat="server" ClientIDMode="Static" CssClass="form-control">
                                <asp:ListItem Value="Zaveri Hall 1">Zaveri Hall 1</asp:ListItem>
                                <asp:ListItem Value="Johari Vault">Johari Vault</asp:ListItem>
                                <asp:ListItem Value="T-Nagar Lab">T-Nagar Lab</asp:ListItem>
                                <asp:ListItem Value="Manek Chowk">Manek Chowk</asp:ListItem>
                                <asp:ListItem Value="South Hall">South Hall</asp:ListItem>
                                <asp:ListItem Value="Varachha Hub">Varachha Hub</asp:ListItem>
                                <asp:ListItem Value="Chandni Chowk">Chandni Chowk</asp:ListItem>
                                <asp:ListItem Value="Casting Floor B">Casting Floor B</asp:ListItem>
                            </asp:DropDownList>
                        </div>
                        <div class="form-group">
                            <label class="form-label" for="txtEditCustSupervisor">Workshop Supervisor</label>
                            <asp:TextBox ID="txtEditCustSupervisor" runat="server" ClientIDMode="Static" CssClass="form-control" />
                        </div>
                    </div>
                </div>

                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancel</button>
                    <asp:Button ID="btnUpdateCust" runat="server"
                        Text="Save Customer Changes" CssClass="btn btn-primary"
                        ValidationGroup="EditCustGroup" CausesValidation="true"
                        OnClick="btnUpdateCust_Click" />
                </div>
            </div>
        </div>
    </div>

    <asp:HiddenField ID="hfCustomersJson" runat="server" ClientIDMode="Static" EnableViewState="false" />

    <script>
        const CUSTOMERS_DATA = JSON.parse((document.getElementById('hfCustomersJson') || {}).value || '{}');
        let activeDetailCustomer = null;

        function openCustomerDetail(code) {
            const c = CUSTOMERS_DATA[code];
            if (!c) return;
            activeDetailCustomer = c;

            const avatar = document.getElementById('det-avatar');
            avatar.textContent = c.initial;
            avatar.className = 'avatar-init ' + (c.colorClass || 'purple');

            document.getElementById('det-company').textContent = c.company;
            document.getElementById('det-sub').textContent = c.city + ' \u00B7 Client Code: ' + c.code;
            document.getElementById('det-contact').textContent = c.contact;
            document.getElementById('det-phone').textContent = c.phone;
            document.getElementById('det-email').textContent = c.email;
            document.getElementById('det-volume').textContent = Number(c.volumeKg).toFixed(1) + ' kg';

            const outEl = document.getElementById('det-outstanding');
            if (c.outstanding > 0) {
                outEl.innerHTML = '&#8377;' + Math.round(c.outstanding).toLocaleString('en-IN');
                outEl.className = 'red';
            } else {
                outEl.textContent = 'Nil';
                outEl.className = 'green';
            }

            const tbody = document.getElementById('det-orders-tbody');
            tbody.innerHTML = '';
            let totalSum = 0;

            if (!c.orders || c.orders.length === 0) {
                tbody.innerHTML = '<tr><td colspan="6" style="text-align:center;color:var(--text-muted);padding:18px;">No orders recorded for this account yet.</td></tr>';
            } else {
                c.orders.forEach(function (o) {
                    totalSum += o.totalAmount;
                    const fulBadge = o.fulfillmentStatus === 'Delivered' ? 'badge-success' : (o.fulfillmentStatus === 'In Transit' ? 'badge-info' : 'badge-warning');
                    const payBadge = o.paymentStatus === 'Paid' ? 'badge-success' : 'badge-danger';
                    const tr = document.createElement('tr');
                    tr.innerHTML = `
                        <td class="cell-primary">${o.orderNumber}</td>
                        <td>${o.orderDate}</td>
                        <td>${o.description}</td>
                        <td class="cell-amount">&#8377;${Math.round(o.totalAmount).toLocaleString('en-IN')}</td>
                        <td><span class="badge ${fulBadge}">${o.fulfillmentStatus}</span></td>
                        <td><span class="badge ${payBadge}">${o.paymentStatus}</span></td>
                    `;
                    tbody.appendChild(tr);
                });
            }

            document.getElementById('det-order-search').value = '';
            document.getElementById('det-orders-count').textContent = (c.orders ? c.orders.length : 0) + ' orders';
            document.getElementById('det-orders-total').innerHTML = 'Total: &#8377;' + Math.round(totalSum).toLocaleString('en-IN');

            bootstrap.Modal.getOrCreateInstance(document.getElementById('customerDetailModal')).show();
        }

        function filterDetailOrders() {
            const q = (document.getElementById('det-order-search').value || '').toLowerCase();
            document.querySelectorAll('#det-orders-tbody tr').forEach(function (tr) {
                tr.style.display = tr.textContent.toLowerCase().includes(q) ? '' : 'none';
            });
        }

        function openEditCustomerFromDetail() {
            if (!activeDetailCustomer) return;
            const c = activeDetailCustomer;

            document.getElementById('hfEditCustCode').value = c.code;
            document.getElementById('edit-cust-code-lbl').textContent = c.code;
            document.getElementById('txtEditCustCompany').value = c.company;
            document.getElementById('txtEditCustContact').value = c.contact;
            document.getElementById('txtEditCustCity').value = c.city;
            document.getElementById('txtEditCustPhone').value = c.phone;
            document.getElementById('txtEditCustEmail').value = c.email;
            document.getElementById('txtEditCustOutstanding').value = c.outstanding;
            document.getElementById('txtEditCustSupervisor').value = c.supervisor || '';

            const wsSel = document.getElementById('ddlEditCustWorkshop');
            if (wsSel && c.workshop) wsSel.value = c.workshop;

            const detModal = bootstrap.Modal.getInstance(document.getElementById('customerDetailModal'));
            if (detModal) detModal.hide();

            setTimeout(function () {
                bootstrap.Modal.getOrCreateInstance(document.getElementById('editCustomerModal')).show();
            }, 150);
        }

        function downloadCustomerStatement() {
            if (!activeDetailCustomer) return;
            const c = activeDetailCustomer;
            let csv = 'Order ID,Date,Description,Amount (INR),Fulfillment,Payment\n';
            (c.orders || []).forEach(function (o) {
                csv += `"${o.orderNumber}","${o.orderDate}","${o.description.replace(/"/g, '""')}",${o.totalAmount},"${o.fulfillmentStatus}","${o.paymentStatus}"\n`;
            });
            const blob = new Blob([csv], { type: 'text/csv;charset=utf-8;' });
            const url = URL.createObjectURL(blob);
            const a = document.createElement('a');
            a.href = url;
            a.download = c.code + '_Statement.csv';
            document.body.appendChild(a);
            a.click();
            document.body.removeChild(a);
            URL.revokeObjectURL(url);
        }

        function filterCustomersByDate() {
            const from = document.getElementById('cust-date-from').value;
            const to = document.getElementById('cust-date-to').value;
            let count = 0;
            document.querySelectorAll('#customers-table tbody tr').forEach(function (row) {
                const d = row.getAttribute('data-date') || '';
                const show = (!from || d >= from) && (!to || d <= to);
                row.style.display = show ? '' : 'none';
                if (show) count++;
            });
            document.getElementById('cust-table-footer').textContent = 'Showing ' + count + ' clients';
        }

        function resetCustomerFilters() {
            document.getElementById('cust-search').value = '';
            document.getElementById('cust-date-from').value = '2026-01-01';
            document.getElementById('cust-date-to').value = '2026-12-31';
            const rows = document.querySelectorAll('#customers-table tbody tr');
            rows.forEach(r => r.style.display = '');
            document.getElementById('cust-table-footer').textContent = 'Showing ' + rows.length + ' clients';
        }
    </script>
</asp:Content>
