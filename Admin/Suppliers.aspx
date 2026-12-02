<%@ Page Title="Supplier Management | SilverCore" Language="C#" MasterPageFile="~/Admin/AdminMaster.Master" AutoEventWireup="true" CodeBehind="Suppliers.aspx.cs" Inherits="merchandise.Admin.Suppliers" %>

<%--
    VALIDATION STRATEGY &mdash; Suppliers.aspx
    All form validation uses ASP.NET server-side controls ONLY (RequiredFieldValidator,
    RegularExpressionValidator, RangeValidator, ValidationSummary, asp:Button).
    Zero HTML5 'required' attributes.
--%>

<asp:Content ID="HeadContentSup" ContentPlaceHolderID="HeadContent" runat="server">
    <style>
        .field-validator { display: block; font-size: 11.5px; color: #dc3545; margin-top: 4px; font-weight: 500; }
        .validation-summary-errors { background: #fff3cd; border: 1px solid #ffc107; border-radius: 6px; padding: 10px 14px; margin-bottom: 14px; font-size: 12.5px; color: #856404; }
        .validation-summary-errors ul { margin: 0; padding-left: 16px; }
    </style>
</asp:Content>

<asp:Content ID="ContentSuppliers" ContentPlaceHolderID="MainContent" runat="server">
    <!-- SECTION: KPI SUMMARY METRIC CARDS -->
    <div class="stats-row">
        <div class="stat-card blue">
            <div class="stat-icon"><svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" style="vertical-align: -2px; margin-right: 6px;"><rect x="4" y="2" width="16" height="20" rx="2" ry="2"/><line x1="9" y1="22" x2="9" y2="22"/><line x1="15" y1="22" x2="15" y2="22"/><line x1="9" y1="6" x2="9" y2="6"/><line x1="15" y1="6" x2="15" y2="6"/><line x1="9" y1="10" x2="9" y2="10"/><line x1="15" y1="10" x2="15" y2="10"/><line x1="9" y1="14" x2="9" y2="14"/><line x1="15" y1="14" x2="15" y2="14"/><line x1="9" y1="18" x2="9" y2="18"/><line x1="15" y1="18" x2="15" y2="18"/></svg></div>
            <div class="stat-label">TOTAL SUPPLIERS</div>
            <div class="stat-value blue"><%= TotalSuppliers %></div>
            <div class="stat-sub">Domestic &amp; international smelters</div>
        </div>

        <div class="stat-card green">
            <div class="stat-icon"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M22 11.08V12a10 10 0 1 1-5.93-9.14"/><polyline points="22 4 12 14.01 9 11.01"/></svg></div>
            <div class="stat-label">ACTIVE</div>
            <div class="stat-value green"><%= ActiveSuppliers %></div>
            <div class="stat-sub">Approved assay vendor contracts</div>
        </div>

        <div class="stat-card purple">
            <div class="stat-icon"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="1" y="3" width="15" height="13"/><polygon points="16 8 20 8 23 11 23 16 16 16 16 8"/><circle cx="5.5" cy="18.5" r="2.5"/><circle cx="18.5" cy="18.5" r="2.5"/></svg></div>
            <div class="stat-label">UPCOMING DELIVERIES</div>
            <div class="stat-value purple"><%= UpcomingDeliveriesCount %></div>
            <div class="stat-sub">Bullion shipments due this cycle</div>
        </div>

        <div class="stat-card orange">
            <div class="stat-icon"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M12 2l3.09 6.26L22 9.27l-5 4.87 1.18 6.88L12 17.77l-6.18 3.25L7 14.14 2 9.27l6.91-1.01L12 2z"/></svg></div>
            <div class="stat-label">AVG. PURITY</div>
            <div class="stat-value orange"><%= AverageAssayedPurity.ToString("0.00") %>%</div>
            <div class="stat-sub">Quality benchmark: &gt;99.50%</div>
        </div>
    </div>

    <!-- SECTION: SUPPLIERS DATA TABLE & SEARCH CONTROLS -->
    <div class="data-table-wrap">
        <div class="table-toolbar">
            <div class="search-input-wrap" style="width: 320px;">
                <span class="search-icon"><svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="11" cy="11" r="8"/><line x1="21" y1="21" x2="16.65" y2="16.65"/></svg></span>
                <input type="text" id="sup-search" placeholder="Search supplier, location, terms, status..." />
            </div>

            <div style="display: flex; gap: 10px; align-items: center;">
                <button type="button" class="btn btn-primary" data-bs-toggle="modal" data-bs-target="#addSupplierModal">
                    <span style="font-size: 16px; line-height: 1;">+</span> Add Supplier
                </button>
            </div>
        </div>

        <div class="date-filter-row">
            <span class="filter-label">Shipment Window:</span>
            <input type="date" id="sup-date-from" class="form-control" style="width: 160px;" value="2026-01-01" />
            <span class="filter-label" style="font-weight: 400; text-transform: lowercase;">to</span>
            <input type="date" id="sup-date-to" class="form-control" style="width: 160px;" value="2026-12-31" />
            <button type="button" class="btn btn-secondary btn-sm" onclick="filterSuppliersByDate()">Filter</button>
            <button type="button" class="btn btn-icon btn-sm" onclick="resetSupplierFilters()" title="Reset filters">&#8634; Reset</button>
        </div>

        <table class="data-table" id="suppliers-table">
            <thead>
                <tr>
                    <th>SUPPLIER</th>
                    <th>LOCATION</th>
                    <th>AVG. PURITY</th>
                    <th>SHIPMENTS</th>
                    <th>LAST SHIPMENT</th>
                    <th>NEXT DELIVERY</th>
                    <th>TERMS</th>
                    <th>RATING</th>
                    <th>STATUS</th>
                    <th style="text-align: right;">ACTION</th>
                </tr>
            </thead>
            <tbody>
                <% foreach (var s in SupplierLedger) { %>
                <tr data-lastdate="<%= s.LastShipmentDate.HasValue ? s.LastShipmentDate.Value.ToString("yyyy-MM-dd") : "" %>">
                    <td>
                        <div class="avatar-cell">
                            <div class="avatar-init <%= Server.HtmlEncode(s.AvatarColorClass) %>"><%= Server.HtmlEncode(s.AvatarInitial) %></div>
                            <div>
                                <div class="cell-primary"><%= Server.HtmlEncode(s.SupplierName) %></div>
                                <div class="cell-secondary"><%= Server.HtmlEncode(s.SupplierCode) %></div>
                            </div>
                        </div>
                    </td>
                    <td><%= Server.HtmlEncode(s.Location) %></td>
                    <td><strong><%= s.AvgPurityPercentage.ToString("0.00") %>%</strong></td>
                    <td><%= s.CompletedShipments %></td>
                    <td><%= s.LastShipmentDate.HasValue ? s.LastShipmentDate.Value.ToString("yyyy-MM-dd") : "-" %></td>
                    <td><%= s.NextDeliveryDate.HasValue ? s.NextDeliveryDate.Value.ToString("yyyy-MM-dd") : "<span class=\"text-muted\">-</span>" %></td>
                    <td><span class="term-badge"><%= Server.HtmlEncode(s.PaymentTerms) %></span></td>
                    <td>
                        <%= RenderStarsHtml(s.Rating) %>
                        <span style="font-size: 12px; font-weight: 600; margin-left: 3px; color: var(--text-primary);"><%= s.Rating.ToString("0.0") %></span>
                    </td>
                    <td>
                        <span class="badge <%= s.Status == "Active" ? "badge-success" : "badge-danger" %>"><%= Server.HtmlEncode(s.Status) %></span>
                    </td>
                    <td style="text-align: right;">
                        <button type="button" class="btn btn-secondary btn-sm" onclick="openEditSupplierModal('<%= Server.HtmlEncode(s.SupplierCode) %>')">
                            Edit
                        </button>
                    </td>
                </tr>
                <% } %>
            </tbody>
        </table>

        <div class="table-footer" id="sup-table-footer">
            Showing <%= SupplierLedger.Count %> suppliers
        </div>
    </div>

    <!-- ========================================================================== -->
    <!-- MODAL 1: ADD SUPPLIER MODAL (Pure .NET Validation)                         -->
    <!-- ========================================================================== -->
    <div class="modal fade" id="addSupplierModal" tabindex="-1" aria-labelledby="addSupplierModalLabel" aria-hidden="true">
        <div class="modal-dialog modal-lg modal-dialog-centered">
            <div class="modal-content">
                <div class="modal-header">
                    <h5 class="modal-title" id="addSupplierModalLabel">Add New Bullion Supplier</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>

                <div class="modal-body">
                    <asp:ValidationSummary ID="vsAddSup" runat="server"
                        ValidationGroup="AddSupGroup" ShowSummary="true" ShowMessageBox="false"
                        DisplayMode="BulletList" HeaderText="Please fix the following errors:"
                        CssClass="validation-summary-errors" />

                    <div class="form-row form-row-2">
                        <div class="form-group">
                            <label class="form-label" for="txtAddSupplierName">Supplier Name *</label>
                            <asp:TextBox ID="txtAddSupplierName" runat="server" CssClass="form-control" placeholder="e.g. Royal Canadian Mint Dist." />
                            <asp:RequiredFieldValidator ID="rfvAddSupName" runat="server"
                                ControlToValidate="txtAddSupplierName" ValidationGroup="AddSupGroup"
                                ErrorMessage="Supplier Name is required." Text="&#9888; Supplier Name is required."
                                CssClass="field-validator" Display="Dynamic" />
                        </div>
                        <div class="form-group">
                            <label class="form-label" for="txtAddSupplierLocation">Location (City, Country / State) *</label>
                            <asp:TextBox ID="txtAddSupplierLocation" runat="server" CssClass="form-control" placeholder="e.g. Ottawa, ON" />
                            <asp:RequiredFieldValidator ID="rfvAddSupLocation" runat="server"
                                ControlToValidate="txtAddSupplierLocation" ValidationGroup="AddSupGroup"
                                ErrorMessage="Location is required." Text="&#9888; Location is required."
                                CssClass="field-validator" Display="Dynamic" />
                        </div>
                    </div>

                    <div class="form-row form-row-2">
                        <div class="form-group">
                            <label class="form-label" for="txtAddSupplierContact">Contact Person *</label>
                            <asp:TextBox ID="txtAddSupplierContact" runat="server" CssClass="form-control" placeholder="e.g. David Vance" />
                            <asp:RequiredFieldValidator ID="rfvAddSupContact" runat="server"
                                ControlToValidate="txtAddSupplierContact" ValidationGroup="AddSupGroup"
                                ErrorMessage="Contact Person is required." Text="&#9888; Contact Person is required."
                                CssClass="field-validator" Display="Dynamic" />
                        </div>
                        <div class="form-group">
                            <label class="form-label" for="txtAddSupplierPhone">Contact Phone *</label>
                            <asp:TextBox ID="txtAddSupplierPhone" runat="server" CssClass="form-control" placeholder="+1 613-555-0199" />
                            <asp:RequiredFieldValidator ID="rfvAddSupPhone" runat="server"
                                ControlToValidate="txtAddSupplierPhone" ValidationGroup="AddSupGroup"
                                ErrorMessage="Phone number is required." Text="&#9888; Phone is required."
                                CssClass="field-validator" Display="Dynamic" />
                            <asp:RegularExpressionValidator ID="revAddSupPhone" runat="server"
                                ControlToValidate="txtAddSupplierPhone" ValidationGroup="AddSupGroup"
                                ValidationExpression="^[+]?[0-9\s\-()]{7,25}$"
                                ErrorMessage="Enter a valid phone number." Text="&#9888; Enter a valid phone number."
                                CssClass="field-validator" Display="Dynamic" />
                        </div>
                    </div>

                    <div class="form-row form-row-3">
                        <div class="form-group">
                            <label class="form-label" for="ddlAddSupTerms">Payment Terms *</label>
                            <asp:DropDownList ID="ddlAddSupTerms" runat="server" CssClass="form-control">
                                <asp:ListItem Value="Net 30">Net 30</asp:ListItem>
                                <asp:ListItem Value="Net 45">Net 45</asp:ListItem>
                                <asp:ListItem Value="Net 60">Net 60</asp:ListItem>
                                <asp:ListItem Value="Advance">Advance</asp:ListItem>
                            </asp:DropDownList>
                        </div>
                        <div class="form-group">
                            <label class="form-label" for="txtAddSupplierPurity">Avg. Assay Purity (%) *</label>
                            <asp:TextBox ID="txtAddSupplierPurity" runat="server" CssClass="form-control" Text="99.90" />
                            <asp:RequiredFieldValidator ID="rfvAddSupPurity" runat="server"
                                ControlToValidate="txtAddSupplierPurity" ValidationGroup="AddSupGroup"
                                ErrorMessage="Assay Purity is required." Text="&#9888; Purity is required."
                                CssClass="field-validator" Display="Dynamic" />
                            <asp:RangeValidator ID="rvAddSupPurity" runat="server"
                                ControlToValidate="txtAddSupplierPurity" ValidationGroup="AddSupGroup"
                                Type="Double" MinimumValue="90" MaximumValue="100"
                                ErrorMessage="Purity must be between 90.00 and 100.00." Text="&#9888; Purity must be 90&ndash;100."
                                CssClass="field-validator" Display="Dynamic" />
                        </div>
                        <div class="form-group">
                            <label class="form-label" for="txtAddSupNextDelivery">Next Delivery Date (Optional)</label>
                            <asp:TextBox ID="txtAddSupNextDelivery" runat="server" TextMode="Date" CssClass="form-control" />
                        </div>
                    </div>

                    <div class="form-row form-row-2">
                        <div class="form-group">
                            <label class="form-label" for="ddlAddSupStatus">Vendor Status *</label>
                            <asp:DropDownList ID="ddlAddSupStatus" runat="server" CssClass="form-control">
                                <asp:ListItem Value="Active" Selected="True">Active</asp:ListItem>
                                <asp:ListItem Value="Inactive">Inactive</asp:ListItem>
                            </asp:DropDownList>
                        </div>
                        <div class="form-group">
                            <label class="form-label" for="txtAddSupRating">Quality Rating (1.0 to 5.0)</label>
                            <asp:TextBox ID="txtAddSupRating" runat="server" CssClass="form-control" Text="4.8" />
                            <asp:RangeValidator ID="rvAddSupRating" runat="server"
                                ControlToValidate="txtAddSupRating" ValidationGroup="AddSupGroup"
                                Type="Double" MinimumValue="1" MaximumValue="5"
                                ErrorMessage="Rating must be between 1.0 and 5.0." Text="&#9888; Rating must be 1.0&ndash;5.0."
                                CssClass="field-validator" Display="Dynamic" />
                        </div>
                    </div>

                    <div class="workshop-section">
                        <div class="workshop-label">REFINERY &amp; WORKSHOP DETAILS</div>
                        <div class="form-row form-row-2">
                            <div class="form-group">
                                <label class="form-label" for="txtAddSupFacility">Refinery Facility / Smelter Unit</label>
                                <asp:TextBox ID="txtAddSupFacility" runat="server" CssClass="form-control" placeholder="e.g. Unit 4 Electrolytic Smelting Hall" />
                            </div>
                            <div class="form-group">
                                <label class="form-label" for="txtAddSupInspector">Assay Inspector / QA Officer</label>
                                <asp:TextBox ID="txtAddSupInspector" runat="server" CssClass="form-control" placeholder="e.g. Dr. H. C. Joshi" />
                            </div>
                        </div>
                        <div class="form-row form-row-2">
                            <div class="form-group">
                                <label class="form-label" for="txtAddSupCapacity">Monthly Ingot Allocation Capacity (kg)</label>
                                <asp:TextBox ID="txtAddSupCapacity" runat="server" CssClass="form-control" Text="1000" />
                            </div>
                            <div class="form-group">
                                <label class="form-label" for="txtAddSupNotes">Refinery Notes &amp; Hallmark Standards</label>
                                <asp:TextBox ID="txtAddSupNotes" runat="server" CssClass="form-control" placeholder="e.g. LBMA accredited bars with bar serial certificates" />
                            </div>
                        </div>
                    </div>
                </div>

                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancel</button>
                    <asp:Button ID="btnAddSupplier" runat="server"
                        Text="Add Supplier" CssClass="btn btn-primary"
                        ValidationGroup="AddSupGroup" CausesValidation="true"
                        OnClick="btnAddSupplier_Click" />
                </div>
            </div>
        </div>
    </div>

    <!-- ========================================================================== -->
    <!-- MODAL 2: EDIT SUPPLIER MODAL (Pure .NET Validation)                        -->
    <!-- ========================================================================== -->
    <div class="modal fade" id="editSupplierModal" tabindex="-1" aria-labelledby="editSupplierModalLabel" aria-hidden="true">
        <div class="modal-dialog modal-lg modal-dialog-centered">
            <div class="modal-content">
                <div class="modal-header">
                    <h5 class="modal-title" id="editSupplierModalLabel">Edit Supplier Details &mdash; <span id="edit-sup-title-label">SUP-01</span></h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>

                <div class="modal-body">
                    <asp:HiddenField ID="hfEditSupplierCode" runat="server" ClientIDMode="Static" />

                    <asp:ValidationSummary ID="vsEditSup" runat="server"
                        ValidationGroup="EditSupGroup" ShowSummary="true" ShowMessageBox="false"
                        DisplayMode="BulletList" HeaderText="Please fix the following errors:"
                        CssClass="validation-summary-errors" />

                    <div class="form-row form-row-2">
                        <div class="form-group">
                            <label class="form-label" for="txtEditSupName">Supplier Name *</label>
                            <asp:TextBox ID="txtEditSupName" runat="server" ClientIDMode="Static" CssClass="form-control" />
                            <asp:RequiredFieldValidator ID="rfvEditSupName" runat="server"
                                ControlToValidate="txtEditSupName" ValidationGroup="EditSupGroup"
                                ErrorMessage="Supplier Name is required." Text="&#9888; Supplier Name is required."
                                CssClass="field-validator" Display="Dynamic" />
                        </div>
                        <div class="form-group">
                            <label class="form-label" for="txtEditSupLocation">Location (City, Country / State) *</label>
                            <asp:TextBox ID="txtEditSupLocation" runat="server" ClientIDMode="Static" CssClass="form-control" />
                            <asp:RequiredFieldValidator ID="rfvEditSupLoc" runat="server"
                                ControlToValidate="txtEditSupLocation" ValidationGroup="EditSupGroup"
                                ErrorMessage="Location is required." Text="&#9888; Location is required."
                                CssClass="field-validator" Display="Dynamic" />
                        </div>
                    </div>

                    <div class="form-row form-row-2">
                        <div class="form-group">
                            <label class="form-label" for="txtEditSupContact">Contact Person *</label>
                            <asp:TextBox ID="txtEditSupContact" runat="server" ClientIDMode="Static" CssClass="form-control" />
                            <asp:RequiredFieldValidator ID="rfvEditSupContact" runat="server"
                                ControlToValidate="txtEditSupContact" ValidationGroup="EditSupGroup"
                                ErrorMessage="Contact Person is required." Text="&#9888; Contact Person is required."
                                CssClass="field-validator" Display="Dynamic" />
                        </div>
                        <div class="form-group">
                            <label class="form-label" for="txtEditSupPhone">Contact Phone *</label>
                            <asp:TextBox ID="txtEditSupPhone" runat="server" ClientIDMode="Static" CssClass="form-control" />
                            <asp:RequiredFieldValidator ID="rfvEditSupPhone" runat="server"
                                ControlToValidate="txtEditSupPhone" ValidationGroup="EditSupGroup"
                                ErrorMessage="Phone is required." Text="&#9888; Phone is required."
                                CssClass="field-validator" Display="Dynamic" />
                            <asp:RegularExpressionValidator ID="revEditSupPhone" runat="server"
                                ControlToValidate="txtEditSupPhone" ValidationGroup="EditSupGroup"
                                ValidationExpression="^[+]?[0-9\s\-()]{7,25}$"
                                ErrorMessage="Enter a valid phone number." Text="&#9888; Enter a valid phone number."
                                CssClass="field-validator" Display="Dynamic" />
                        </div>
                    </div>

                    <div class="form-row form-row-3">
                        <div class="form-group">
                            <label class="form-label" for="ddlEditSupTerms">Payment Terms *</label>
                            <asp:DropDownList ID="ddlEditSupTerms" runat="server" ClientIDMode="Static" CssClass="form-control">
                                <asp:ListItem Value="Net 30">Net 30</asp:ListItem>
                                <asp:ListItem Value="Net 45">Net 45</asp:ListItem>
                                <asp:ListItem Value="Net 60">Net 60</asp:ListItem>
                                <asp:ListItem Value="Advance">Advance</asp:ListItem>
                            </asp:DropDownList>
                        </div>
                        <div class="form-group">
                            <label class="form-label" for="txtEditSupPurity">Avg. Assay Purity (%) *</label>
                            <asp:TextBox ID="txtEditSupPurity" runat="server" ClientIDMode="Static" CssClass="form-control" />
                            <asp:RequiredFieldValidator ID="rfvEditSupPurity" runat="server"
                                ControlToValidate="txtEditSupPurity" ValidationGroup="EditSupGroup"
                                ErrorMessage="Assay Purity is required." Text="&#9888; Purity is required."
                                CssClass="field-validator" Display="Dynamic" />
                            <asp:RangeValidator ID="rvEditSupPurity" runat="server"
                                ControlToValidate="txtEditSupPurity" ValidationGroup="EditSupGroup"
                                Type="Double" MinimumValue="90" MaximumValue="100"
                                ErrorMessage="Purity must be between 90.00 and 100.00." Text="&#9888; Purity must be 90&ndash;100."
                                CssClass="field-validator" Display="Dynamic" />
                        </div>
                        <div class="form-group">
                            <label class="form-label" for="txtEditSupNextDelivery">Next Delivery Date</label>
                            <asp:TextBox ID="txtEditSupNextDelivery" runat="server" ClientIDMode="Static" TextMode="Date" CssClass="form-control" />
                        </div>
                    </div>

                    <div class="form-row form-row-2">
                        <div class="form-group">
                            <label class="form-label" for="ddlEditSupStatus">Vendor Status *</label>
                            <asp:DropDownList ID="ddlEditSupStatus" runat="server" ClientIDMode="Static" CssClass="form-control">
                                <asp:ListItem Value="Active">Active</asp:ListItem>
                                <asp:ListItem Value="Inactive">Inactive</asp:ListItem>
                            </asp:DropDownList>
                        </div>
                        <div class="form-group">
                            <label class="form-label" for="txtEditSupRating">Quality Rating</label>
                            <asp:TextBox ID="txtEditSupRating" runat="server" ClientIDMode="Static" CssClass="form-control" />
                            <asp:RangeValidator ID="rvEditSupRating" runat="server"
                                ControlToValidate="txtEditSupRating" ValidationGroup="EditSupGroup"
                                Type="Double" MinimumValue="1" MaximumValue="5"
                                ErrorMessage="Rating must be between 1.0 and 5.0." Text="&#9888; Rating must be 1.0&ndash;5.0."
                                CssClass="field-validator" Display="Dynamic" />
                        </div>
                    </div>

                    <div class="workshop-section">
                        <div class="workshop-label">REFINERY &amp; WORKSHOP DETAILS</div>
                        <div class="form-row form-row-2">
                            <div class="form-group">
                                <label class="form-label" for="txtEditSupFacility">Refinery Facility / Smelter Unit</label>
                                <asp:TextBox ID="txtEditSupFacility" runat="server" ClientIDMode="Static" CssClass="form-control" />
                            </div>
                            <div class="form-group">
                                <label class="form-label" for="txtEditSupInspector">Assay Inspector / QA Officer</label>
                                <asp:TextBox ID="txtEditSupInspector" runat="server" ClientIDMode="Static" CssClass="form-control" />
                            </div>
                        </div>
                        <div class="form-row form-row-2">
                            <div class="form-group">
                                <label class="form-label" for="txtEditSupCapacity">Monthly Ingot Allocation Capacity (kg)</label>
                                <asp:TextBox ID="txtEditSupCapacity" runat="server" ClientIDMode="Static" CssClass="form-control" />
                            </div>
                            <div class="form-group">
                                <label class="form-label" for="txtEditSupNotes">Refinery Notes &amp; Hallmark Standards</label>
                                <asp:TextBox ID="txtEditSupNotes" runat="server" ClientIDMode="Static" CssClass="form-control" />
                            </div>
                        </div>
                    </div>
                </div>

                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancel</button>
                    <asp:Button ID="btnUpdateSupplier" runat="server"
                        Text="Update Supplier" CssClass="btn btn-primary"
                        ValidationGroup="EditSupGroup" CausesValidation="true"
                        OnClick="btnUpdateSupplier_Click" />
                </div>
            </div>
        </div>
    </div>

    <script>
        const SUPPLIERS_DATA = <%= SuppliersJson %>;

        function openEditSupplierModal(code) {
            const s = SUPPLIERS_DATA[code];
            if (!s) return;

            document.getElementById('hfEditSupplierCode').value = s.code;
            document.getElementById('edit-sup-title-label').textContent = s.name + ' (' + s.code + ')';
            document.getElementById('txtEditSupName').value = s.name;
            document.getElementById('txtEditSupLocation').value = s.location;
            document.getElementById('txtEditSupContact').value = s.contact;
            document.getElementById('txtEditSupPhone').value = s.phone;
            document.getElementById('ddlEditSupTerms').value = s.terms;
            document.getElementById('txtEditSupPurity').value = s.purity;
            document.getElementById('txtEditSupNextDelivery').value = s.nextDelivery || '';
            document.getElementById('ddlEditSupStatus').value = s.status;
            document.getElementById('txtEditSupRating').value = s.rating;
            document.getElementById('txtEditSupFacility').value = s.facility || '';
            document.getElementById('txtEditSupInspector').value = s.inspector || '';
            document.getElementById('txtEditSupCapacity').value = s.capacity || 0;
            document.getElementById('txtEditSupNotes').value = s.notes || '';

            bootstrap.Modal.getOrCreateInstance(document.getElementById('editSupplierModal')).show();
        }

        function filterSuppliersByDate() {
            const from = document.getElementById('sup-date-from').value;
            const to = document.getElementById('sup-date-to').value;
            let count = 0;
            document.querySelectorAll('#suppliers-table tbody tr').forEach(function (row) {
                const d = row.getAttribute('data-lastdate') || '';
                const show = !d || ((!from || d >= from) && (!to || d <= to));
                row.style.display = show ? '' : 'none';
                if (show) count++;
            });
            document.getElementById('sup-table-footer').textContent = 'Showing ' + count + ' suppliers';
        }

        function resetSupplierFilters() {
            document.getElementById('sup-search').value = '';
            document.getElementById('sup-date-from').value = '2026-01-01';
            document.getElementById('sup-date-to').value = '2026-12-31';
            const rows = document.querySelectorAll('#suppliers-table tbody tr');
            rows.forEach(r => r.style.display = '');
            document.getElementById('sup-table-footer').textContent = 'Showing ' + rows.length + ' suppliers';
        }
    </script>
</asp:Content>
