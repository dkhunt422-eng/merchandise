<%@ Page Title="My Account | SilverCore Customer Portal" Language="C#" MasterPageFile="~/Customer/CustomerMaster.Master" AutoEventWireup="true" CodeBehind="MyAccount.aspx.cs" Inherits="merchandise.Customer.MyAccount" %>

<asp:Content ID="HeadContentArea" ContentPlaceHolderID="HeadContent" runat="server">
    <style>
        .edit-profile-btn { display: inline-flex; align-items: center; gap: 6px; }
        .field-validator { display: block; font-size: 11.5px; color: #dc3545; margin-top: 4px; font-weight: 500; }
        .validation-summary-errors { background: #fff3cd; border: 1px solid #ffc107; border-radius: 6px; padding: 10px 14px; margin-bottom: 14px; font-size: 12.5px; color: #856404; }
        .validation-summary-errors ul { margin: 0; padding-left: 16px; }
    </style>
</asp:Content>

<asp:Content ID="MainContentArea" ContentPlaceHolderID="MainContent" runat="server">

    <div class="account-layout">
        <!-- LEFT COLUMN: Account Profile Card & Tier Privileges -->
        <div class="account-profile-card">
            <div class="profile-avatar"><%= Server.HtmlEncode(CustomerProfile.AvatarInitial) %></div>
            <h2 class="profile-name"><%= Server.HtmlEncode(CustomerProfile.ContactPerson) %></h2>
            <div class="profile-company"><%= Server.HtmlEncode(CustomerProfile.CompanyName) %></div>
            <div class="profile-email"><%= Server.HtmlEncode(CustomerProfile.Email) %></div>

            <div style="margin-bottom: 20px;">
                <span class="badge badge-success">&#10003; KYC Verified &middot; Tier 1 Bullion Partner</span>
            </div>

            <div class="account-benefits">
                <div class="benefits-title">ACCOUNT BENEFITS</div>
                <div class="benefit-item"><span class="benefit-check">&#10003;</span><span>Dedicated account manager</span></div>
                <div class="benefit-item"><span class="benefit-check">&#10003;</span><span>Volume discount on bulk orders</span></div>
                <div class="benefit-item"><span class="benefit-check">&#10003;</span><span>Access to exclusive rate cards</span></div>
                <div class="benefit-item"><span class="benefit-check">&#10003;</span><span>Priority order processing</span></div>
            </div>
        </div>

        <!-- RIGHT COLUMN: Detailed Enterprise Records & Account Summary -->
        <div class="account-details-card">
            <div class="account-details-header">
                <div>
                    <h2 class="card-title" style="margin: 0;">Account Details</h2>
                    <div class="cell-secondary">Verified business records registered with SilverCore Clearing</div>
                </div>
                <button type="button" class="btn btn-secondary btn-sm edit-profile-btn" data-bs-toggle="modal" data-bs-target="#editProfileModal">
                    <svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                        <path d="M12 20h9"/><path d="M16.5 3.5a2.121 2.121 0 0 1 3 3L7 19l-4 1 1-4L16.5 3.5z"/>
                    </svg>
                    Edit Profile
                </button>
            </div>

            <div class="details-grid">
                <div class="detail-item"><label>Full Name</label><span><%= Server.HtmlEncode(CustomerProfile.ContactPerson) %></span></div>
                <div class="detail-item"><label>Company</label><span><%= Server.HtmlEncode(CustomerProfile.CompanyName) %></span></div>
                <div class="detail-item"><label>Email Address</label><span><%= Server.HtmlEncode(CustomerProfile.Email) %></span></div>
                <div class="detail-item"><label>Customer ID</label><span class="term-badge"><%= Server.HtmlEncode(CustomerProfile.CustomerCode) %></span></div>
                <div class="detail-item"><label>Phone Number</label><span><%= Server.HtmlEncode(CustomerProfile.Phone) %></span></div>
                <div class="detail-item"><label>City</label><span><%= Server.HtmlEncode(CustomerProfile.City) %></span></div>
            </div>

            <div class="account-summary-section">
                <h3 class="summary-title">Account Summary</h3>
                <div class="account-stats-grid">
                    <div class="account-stat">
                        <div class="account-stat-label">Total Purchases</div>
                        <div class="account-stat-value" style="color: #06b6d4;">&#8377;<%= TotalPurchasesCompact %></div>
                    </div>
                    <div class="account-stat">
                        <div class="account-stat-label">Total Volume</div>
                        <div class="account-stat-value"><%= Server.HtmlEncode(TotalVolumeText) %></div>
                    </div>
                    <div class="account-stat">
                        <div class="account-stat-label">Outstanding</div>
                        <div class="account-stat-value <%= CustomerProfile.OutstandingBalance > 0 ? "red" : "green" %>" style="color: <%= CustomerProfile.OutstandingBalance > 0 ? "var(--danger)" : "var(--success)" %>;">&#8377;<%= OutstandingCompact %></div>
                    </div>
                    <div class="account-stat">
                        <div class="account-stat-label">Orders Placed</div>
                        <div class="account-stat-value"><%= OrdersPlaced %></div>
                    </div>
                    <div class="account-stat">
                        <div class="account-stat-label">Orders Delivered</div>
                        <div class="account-stat-value green" style="color: var(--success);"><%= OrdersDelivered %></div>
                    </div>
                    <div class="account-stat">
                        <div class="account-stat-label">Member Since</div>
                        <div class="account-stat-value" style="font-size: 16px; font-weight: 700;"><%= Server.HtmlEncode(MemberSince) %></div>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- EDIT PROFILE MODAL (100% Pure ASP.NET Validation) -->
    <div class="modal fade" id="editProfileModal" tabindex="-1" aria-labelledby="editProfileModalLabel" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content">
                <div class="modal-header">
                    <div>
                        <h5 class="modal-title" id="editProfileModalLabel">Edit Customer Profile</h5>
                        <div class="cell-secondary">Update authorized representative contact and billing details</div>
                    </div>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>

                <div class="modal-body">
                    <asp:ValidationSummary ID="vsEditProfile" runat="server"
                        ValidationGroup="EditProfileGroup" ShowSummary="true" ShowMessageBox="false"
                        DisplayMode="BulletList" HeaderText="Please fix the following errors:"
                        CssClass="validation-summary-errors" />

                    <div class="form-group">
                        <label class="form-label" for="txtProfileName">Authorized Contact Name</label>
                        <asp:TextBox ID="txtProfileName" runat="server" CssClass="form-control" />
                        <asp:RequiredFieldValidator ID="rfvProfileName" runat="server"
                            ControlToValidate="txtProfileName" ValidationGroup="EditProfileGroup"
                            ErrorMessage="Contact Name is required." Text="&#9888; Contact Name is required."
                            CssClass="field-validator" Display="Dynamic" />
                    </div>

                    <div class="form-group">
                        <label class="form-label">Company Name (KYC Locked)</label>
                        <input type="text" class="form-control" value="<%= Server.HtmlEncode(CustomerProfile.CompanyName) %>" readonly style="background-color: #f1f5f9; cursor: not-allowed;" />
                        <span class="cell-secondary" style="font-size: 11px;">To change registered corporate legal entity, please contact your account manager.</span>
                    </div>

                    <div class="form-group">
                        <label class="form-label" for="txtProfileEmail">Official Email Address</label>
                        <asp:TextBox ID="txtProfileEmail" runat="server" TextMode="Email" CssClass="form-control" />
                        <asp:RequiredFieldValidator ID="rfvProfileEmail" runat="server"
                            ControlToValidate="txtProfileEmail" ValidationGroup="EditProfileGroup"
                            ErrorMessage="Email address is required." Text="&#9888; Email is required."
                            CssClass="field-validator" Display="Dynamic" />
                        <asp:RegularExpressionValidator ID="revProfileEmail" runat="server"
                            ControlToValidate="txtProfileEmail" ValidationGroup="EditProfileGroup"
                            ValidationExpression="^[a-zA-Z0-9._%+\-]+@[a-zA-Z0-9.\-]+\.[a-zA-Z]{2,}$"
                            ErrorMessage="Enter a valid email address (e.g. user@domain.com)." Text="&#9888; Enter a valid email address."
                            CssClass="field-validator" Display="Dynamic" />
                    </div>

                    <div class="form-row form-row-2">
                        <div class="form-group">
                            <label class="form-label" for="txtProfilePhone">Phone Number</label>
                            <asp:TextBox ID="txtProfilePhone" runat="server" CssClass="form-control" />
                            <asp:RequiredFieldValidator ID="rfvProfilePhone" runat="server"
                                ControlToValidate="txtProfilePhone" ValidationGroup="EditProfileGroup"
                                ErrorMessage="Phone number is required." Text="&#9888; Phone is required."
                                CssClass="field-validator" Display="Dynamic" />
                            <asp:RegularExpressionValidator ID="revProfilePhone" runat="server"
                                ControlToValidate="txtProfilePhone" ValidationGroup="EditProfileGroup"
                                ValidationExpression="^[+]?[0-9\s\-()]{7,25}$"
                                ErrorMessage="Enter a valid phone number." Text="&#9888; Enter a valid phone number."
                                CssClass="field-validator" Display="Dynamic" />
                        </div>
                        <div class="form-group">
                            <label class="form-label" for="txtProfileCity">City</label>
                            <asp:TextBox ID="txtProfileCity" runat="server" CssClass="form-control" />
                            <asp:RequiredFieldValidator ID="rfvProfileCity" runat="server"
                                ControlToValidate="txtProfileCity" ValidationGroup="EditProfileGroup"
                                ErrorMessage="City is required." Text="&#9888; City is required."
                                CssClass="field-validator" Display="Dynamic" />
                        </div>
                    </div>

                    <div class="form-group">
                        <label class="form-label" for="txtProfileAddress">Registered Vault Delivery Address</label>
                        <asp:TextBox ID="txtProfileAddress" runat="server" TextMode="MultiLine" Rows="2" CssClass="form-control" />
                    </div>
                </div>

                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancel</button>
                    <asp:Button ID="btnSaveProfile" runat="server"
                        Text="Save Changes" CssClass="btn btn-primary"
                        ValidationGroup="EditProfileGroup" CausesValidation="true"
                        OnClick="btnSaveProfile_Click" />
                </div>
            </div>
        </div>
    </div>

</asp:Content>

<asp:Content ID="ScriptsContentArea" ContentPlaceHolderID="ScriptsContent" runat="server">
</asp:Content>
