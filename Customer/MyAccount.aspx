<%@ Page Title="My Account | SilverCore Customer Portal" Language="C#" MasterPageFile="~/Customer/CustomerMaster.Master" AutoEventWireup="true" CodeBehind="MyAccount.aspx.cs" Inherits="merchandise.Customer.MyAccount" %>

<%-- 
    ========================================================================
    SILVERCORE CLIENT COMMERCE PLATFORM - MY ACCOUNT PROFILE & KYC
    ========================================================================
    File: Customer/MyAccount.aspx
    Purpose: Profile overview and institutional account settings for authenticated
             bullion clients. Provides verified business identifiers, tier benefits,
             contact records, and cumulative volume analytics.
    Layout:
      - account-layout (2-column layout):
        * Left Column (account-profile-card): Avatar initials, name, company, email, and VIP tier benefits.
        * Right Column (account-details-card):
          - Header with "Edit Profile" modal trigger.
          - 2-column details-grid (Name, Company, Email, ID, Phone, City).
          - 3-column account-stats-grid summary (Purchases, Volume, Outstanding, Orders Placed/Delivered, Tenure).
      - Edit Profile Modal: Bootstrap 5 popup allowing client contact updates.
    ========================================================================
--%>

<asp:Content ID="HeadContentArea" ContentPlaceHolderID="HeadContent" runat="server">
    <%-- Page-specific CSS enhancements for account settings --%>
    <style>
        .edit-profile-btn {
            display: inline-flex;
            align-items: center;
            gap: 6px;
        }
        /* .field-validator: Inline error shown below each invalid asp:TextBox field */
        .field-validator { display: block; font-size: 11.5px; color: #dc3545; margin-top: 4px; font-weight: 500; }
        /* .validation-summary-errors: Summary error box at top of Edit Profile modal */
        .validation-summary-errors { background: #fff3cd; border: 1px solid #ffc107; border-radius: 6px; padding: 10px 14px; margin-bottom: 14px; font-size: 12.5px; color: #856404; }
        .validation-summary-errors ul { margin: 0; padding-left: 16px; }
    </style>
</asp:Content>

<asp:Content ID="MainContentArea" ContentPlaceHolderID="MainContent" runat="server">
    
    <%-- ==================================================================== --%>
    <%-- SECTION 1: TWO-COLUMN ACCOUNT PROFILE LAYOUT                         --%>
    <%-- Description: Splits the view into a profile sidebar on the left and   --%>
    <%--              detailed business metadata and statistics on the right. --%>
    <%-- ==================================================================== --%>
    <!-- ACCOUNT LAYOUT: 280px left identity card + flexible right details pane -->
    <div class="account-layout">
        
        <!-- ================================================================ -->
        <!-- LEFT COLUMN: Account Profile Card & Tier Privileges              -->
        <!-- ================================================================ -->
        <!-- PROFILE CARD: Displays client branding, avatar, contact email, and active institutional benefits -->
        <div class="account-profile-card">
            
            <!-- Profile Avatar (Initials: P) -->
            <div class="profile-avatar">P</div>
            
            <!-- Primary Account Holder Name -->
            <h2 class="profile-name">Priya Mehta</h2>
            
            <!-- Corporate Entity -->
            <div class="profile-company">Priya Ornaments Pvt Ltd</div>
            
            <!-- Registered Contact Email -->
            <div class="profile-email">priya@priyaornaments.com</div>
            
            <!-- Verified Account Status Pill -->
            <div style="margin-bottom: 20px;">
                <span class="badge badge-success">&#10003; KYC Verified &middot; Tier 1 Bullion Partner</span>
            </div>

            <!-- ACCOUNT BENEFITS SECTION: Lists privileges accorded to this institutional account -->
            <div class="account-benefits">
                <div class="benefits-title">ACCOUNT BENEFITS</div>
                
                <!-- Benefit 1: Dedicated Account Manager -->
                <div class="benefit-item">
                    <span class="benefit-check">&#10003;</span>
                    <span>Dedicated account manager</span>
                </div>

                <!-- Benefit 2: Volume Discount -->
                <div class="benefit-item">
                    <span class="benefit-check">&#10003;</span>
                    <span>Volume discount on bulk orders</span>
                </div>

                <!-- Benefit 3: Rate Cards Access -->
                <div class="benefit-item">
                    <span class="benefit-check">&#10003;</span>
                    <span>Access to exclusive rate cards</span>
                </div>

                <!-- Benefit 4: Priority Processing -->
                <div class="benefit-item">
                    <span class="benefit-check">&#10003;</span>
                    <span>Priority order processing</span>
                </div>
            </div>

        </div>

        <!-- ================================================================ -->
        <!-- RIGHT COLUMN: Detailed Enterprise Records & Account Summary      -->
        <!-- ================================================================ -->
        <!-- DETAILS CARD: Comprehensive company metadata and cumulative procurement summary -->
        <div class="account-details-card">
            
            <!-- CARD HEADER: Section title and interactive Edit Profile modal launcher -->
            <div class="account-details-header">
                <div>
                    <h2 class="card-title" style="margin: 0;">Account Details</h2>
                    <div class="cell-secondary">Verified business records registered with SilverCore Clearing</div>
                </div>
                <!-- Edit Profile Button: Triggers Bootstrap 5 #editProfileModal -->
                <button type="button" class="btn btn-secondary btn-sm edit-profile-btn" data-bs-toggle="modal" data-bs-target="#editProfileModal">
                    <svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                        <path d="M12 20h9"/><path d="M16.5 3.5a2.121 2.121 0 0 1 3 3L7 19l-4 1 1-4L16.5 3.5z"/>
                    </svg>
                    Edit Profile
                </button>
            </div>

            <!-- DETAILS GRID: 2-column key-value matrix of customer data -->
            <!-- DETAILS GRID: Full Name, Company, Email, Customer ID, Phone, and City -->
            <div class="details-grid">
                <!-- Field 1: Full Name -->
                <div class="detail-item">
                    <label>Full Name</label>
                    <span id="lbl-fullname">Priya Mehta</span>
                </div>

                <!-- Field 2: Company -->
                <div class="detail-item">
                    <label>Company</label>
                    <span id="lbl-company">Priya Ornaments Pvt Ltd</span>
                </div>

                <!-- Field 3: Email Address -->
                <div class="detail-item">
                    <label>Email Address</label>
                    <span id="lbl-email">priya@priyaornaments.com</span>
                </div>

                <!-- Field 4: Customer ID -->
                <div class="detail-item">
                    <label>Customer ID</label>
                    <span id="lbl-custid" class="term-badge">C-102X</span>
                </div>

                <!-- Field 5: Phone Number -->
                <div class="detail-item">
                    <label>Phone Number</label>
                    <span id="lbl-phone">+91 98200 11234</span>
                </div>

                <!-- Field 6: City / Jurisdiction -->
                <div class="detail-item">
                    <label>City</label>
                    <span id="lbl-city">Mumbai</span>
                </div>
            </div>

            <!-- ACCOUNT SUMMARY SECTION: 6 stat boxes arranged in a 3-column grid -->
            <!-- ACCOUNT SUMMARY: Cumulative lifetime metrics (Purchases, Weight Volume, Debt, Order Counts, Tenure) -->
            <div class="account-summary-section">
                <h3 class="summary-title">Account Summary</h3>
                
                <div class="account-stats-grid">
                    <!-- Stat 1: Total Purchases -->
                    <div class="account-stat">
                        <div class="account-stat-label">Total Purchases</div>
                        <div class="account-stat-value" style="color: #06b6d4;">&#8377;3.20 L</div>
                    </div>

                    <!-- Stat 2: Total Volume (Physical weight delivered) -->
                    <div class="account-stat">
                        <div class="account-stat-label">Total Volume</div>
                        <div class="account-stat-value">482.4 kg</div>
                    </div>

                    <!-- Stat 3: Outstanding (Delinquent / Pending Balance) -->
                    <div class="account-stat">
                        <div class="account-stat-label">Outstanding</div>
                        <div class="account-stat-value red" style="color: var(--danger);">&#8377;124K</div>
                    </div>

                    <!-- Stat 4: Orders Placed -->
                    <div class="account-stat">
                        <div class="account-stat-label">Orders Placed</div>
                        <div class="account-stat-value">6</div>
                    </div>

                    <!-- Stat 5: Orders Delivered -->
                    <div class="account-stat">
                        <div class="account-stat-label">Orders Delivered</div>
                        <div class="account-stat-value green" style="color: var(--success);">6</div>
                    </div>

                    <!-- Stat 6: Member Since -->
                    <div class="account-stat">
                        <div class="account-stat-label">Member Since</div>
                        <div class="account-stat-value" style="font-size: 16px; font-weight: 700;">Jan 2024</div>
                    </div>
                </div>

            </div>

        </div>

    </div>

    <%-- ==================================================================== --%>
    <%-- SECTION 2: EDIT PROFILE BOOTSTRAP 5 MODAL WITH .NET VALIDATION       --%>
    <%-- Description: All validation uses ASP.NET server-side controls only.  --%>
    <%--   Validators: RequiredFieldValidator, RegularExpressionValidator      --%>
    <%--   ValidationGroup="EditProfileGroup" scopes to this modal only.      --%>
    <%-- ==================================================================== --%>
    <!-- MODAL: Edit Profile Dialog -->
    <div class="modal fade" id="editProfileModal" tabindex="-1" aria-labelledby="editProfileModalLabel" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content">
                
                <!-- MODAL HEADER -->
                <div class="modal-header">
                    <div>
                        <h5 class="modal-title" id="editProfileModalLabel">Edit Customer Profile</h5>
                        <div class="cell-secondary">Update authorized representative contact and billing details</div>
                    </div>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>

                <!-- MODAL BODY: Interactive form fields with .NET validation controls -->
                <div class="modal-body">

                    <%--
                        VALIDATION SUMMARY (asp:ValidationSummary)
                        Collects all "EditProfileGroup" error messages in one box.
                        ShowMessageBox="false" = no browser alert() popup.
                        DisplayMode="BulletList" = renders as a <ul> list.
                    --%>
                    <asp:ValidationSummary ID="vsEditProfile" runat="server"
                        ValidationGroup="EditProfileGroup"
                        ShowSummary="true" ShowMessageBox="false"
                        DisplayMode="BulletList"
                        HeaderText="Please fix the following errors:"
                        CssClass="validation-summary-errors" />

                    <!-- Authorized Contact Name -->
                    <div class="form-group">
                        <label class="form-label" for="txtProfileName">Authorized Contact Name</label>
                        <%-- asp:TextBox: replaces plain <input> to enable .NET validation --%>
                        <asp:TextBox ID="txtProfileName" runat="server"
                            CssClass="form-control"
                            Text="Priya Mehta" />
                        <%-- RequiredFieldValidator: Contact Name must not be blank --%>
                        <asp:RequiredFieldValidator ID="rfvProfileName" runat="server"
                            ControlToValidate="txtProfileName"
                            ValidationGroup="EditProfileGroup"
                            ErrorMessage="Contact Name is required."
                            Text="&#9888; Contact Name is required."
                            CssClass="field-validator" Display="Dynamic" />
                    </div>

                    <!-- Company Name (Disabled / Requires legal KYC documentation to modify) -->
                    <div class="form-group">
                        <label class="form-label" for="edit-company">Company Name (KYC Locked)</label>
                        <input type="text" class="form-control" id="edit-company" value="Priya Ornaments Pvt Ltd" readonly style="background-color: #f1f5f9; cursor: not-allowed;" />
                        <span class="cell-secondary" style="font-size: 11px;">To change registered corporate legal entity, please contact your account manager.</span>
                    </div>

                    <!-- Official Email Address -->
                    <div class="form-group">
                        <label class="form-label" for="txtProfileEmail">Official Email Address</label>
                        <%-- Email TextBox: TextMode="Email" renders as <input type="email"> --%>
                        <asp:TextBox ID="txtProfileEmail" runat="server"
                            TextMode="Email"
                            CssClass="form-control"
                            Text="priya@priyaornaments.com" />
                        <%-- RequiredFieldValidator: Email must not be blank --%>
                        <asp:RequiredFieldValidator ID="rfvProfileEmail" runat="server"
                            ControlToValidate="txtProfileEmail"
                            ValidationGroup="EditProfileGroup"
                            ErrorMessage="Email address is required."
                            Text="&#9888; Email is required."
                            CssClass="field-validator" Display="Dynamic" />
                        <%--
                            RegularExpressionValidator: validates standard email format.
                            ValidationExpression uses RFC-compatible email regex pattern.
                        --%>
                        <asp:RegularExpressionValidator ID="revProfileEmail" runat="server"
                            ControlToValidate="txtProfileEmail"
                            ValidationGroup="EditProfileGroup"
                            ValidationExpression="^[a-zA-Z0-9._%+\-]+@[a-zA-Z0-9.\-]+\.[a-zA-Z]{2,}$"
                            ErrorMessage="Enter a valid email address (e.g. user@domain.com)."
                            Text="&#9888; Enter a valid email address."
                            CssClass="field-validator" Display="Dynamic" />
                    </div>

                    <!-- Phone Number & City Grid -->
                    <div class="form-row form-row-2">
                        <div class="form-group">
                            <label class="form-label" for="txtProfilePhone">Phone Number</label>
                            <asp:TextBox ID="txtProfilePhone" runat="server"
                                CssClass="form-control"
                                Text="+91 98200 11234" />
                            <%-- RequiredFieldValidator: Phone must not be blank --%>
                            <asp:RequiredFieldValidator ID="rfvProfilePhone" runat="server"
                                ControlToValidate="txtProfilePhone"
                                ValidationGroup="EditProfileGroup"
                                ErrorMessage="Phone number is required."
                                Text="&#9888; Phone is required."
                                CssClass="field-validator" Display="Dynamic" />
                            <%--
                                RegularExpressionValidator: validates phone format.
                                Allows +, digits, spaces, dashes, parentheses.
                            --%>
                            <asp:RegularExpressionValidator ID="revProfilePhone" runat="server"
                                ControlToValidate="txtProfilePhone"
                                ValidationGroup="EditProfileGroup"
                                ValidationExpression="^[+]?[0-9\s\-()]{7,25}$"
                                ErrorMessage="Enter a valid phone number."
                                Text="&#9888; Enter a valid phone number."
                                CssClass="field-validator" Display="Dynamic" />
                        </div>
                        <div class="form-group">
                            <label class="form-label" for="txtProfileCity">City</label>
                            <asp:TextBox ID="txtProfileCity" runat="server"
                                CssClass="form-control"
                                Text="Mumbai" />
                            <%-- RequiredFieldValidator: City must not be blank --%>
                            <asp:RequiredFieldValidator ID="rfvProfileCity" runat="server"
                                ControlToValidate="txtProfileCity"
                                ValidationGroup="EditProfileGroup"
                                ErrorMessage="City is required."
                                Text="&#9888; City is required."
                                CssClass="field-validator" Display="Dynamic" />
                        </div>
                    </div>

                    <!-- Vault Delivery Address (optional, no validation) -->
                    <div class="form-group">
                        <label class="form-label" for="edit-address">Registered Vault Delivery Address</label>
                        <textarea class="form-control" id="edit-address" rows="2">Unit 402, Zaveri Bazaar Bullion House, Kalbadevi, Mumbai - 400002</textarea>
                    </div>
                </div>

                <!-- MODAL FOOTER -->
                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancel</button>
                    <%--
                        asp:Button with ValidationGroup="EditProfileGroup":
                        - CausesValidation="true" (default) triggers all validators in "EditProfileGroup"
                        - ASP.NET's client-side validator JS fires first (keeps modal open on error)
                        - If all validators pass: btnSaveProfile_Click runs server-side
                        - Page.IsValid is checked in the handler as defence-in-depth
                    --%>
                    <asp:Button ID="btnSaveProfile" runat="server"
                        Text="Save Changes"
                        CssClass="btn btn-primary"
                        ValidationGroup="EditProfileGroup"
                        CausesValidation="true"
                        OnClick="btnSaveProfile_Click" />
                </div>

            </div>
        </div>
    </div>

</asp:Content>

<asp:Content ID="ScriptsContentArea" ContentPlaceHolderID="ScriptsContent" runat="server">
    <%-- ==================================================================== --%>
    <%-- SECTION 3: CLIENT PROFILE INTERACTION SCRIPTS                        --%>
    <%-- Description: Handles client-side modal submission and DOM updates    --%>
    <%-- ==================================================================== --%>
    <script>
        /**
         * saveProfileChanges:
         * Simulates persisting updated client profile metadata and immediately reflects
         * the new values in the UI DOM elements.
         */
        function saveProfileChanges() {
            const newName = document.getElementById('edit-fullname').value.trim();
            const newEmail = document.getElementById('edit-email').value.trim();
            const newPhone = document.getElementById('edit-phone').value.trim();
            const newCity = document.getElementById('edit-city').value.trim();

            if (!newName || !newEmail || !newPhone || !newCity) {
                alert('Please ensure all required fields are completed before saving.');
                return;
            }

            // Update DOM display fields
            document.getElementById('lbl-fullname').textContent = newName;
            document.getElementById('lbl-email').textContent = newEmail;
            document.getElementById('lbl-phone').textContent = newPhone;
            document.getElementById('lbl-city').textContent = newCity;

            // Also update left sidebar profile name and email
            const profileNameEl = document.querySelector('.profile-name');
            const profileEmailEl = document.querySelector('.profile-email');
            if (profileNameEl) profileNameEl.textContent = newName;
            if (profileEmailEl) profileEmailEl.textContent = newEmail;

            alert('Profile successfully updated!\nChanges have been saved to your SilverCore institutional account.');

            // Dismiss the modal
            const modalEl = document.getElementById('editProfileModal');
            const modalInstance = bootstrap.Modal.getInstance(modalEl);
            if (modalInstance) {
                modalInstance.hide();
            }
        }
    </script>
</asp:Content>
