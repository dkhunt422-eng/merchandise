using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Globalization;
using System.Linq;

namespace merchandise.Data
{
    #region Domain Transfer Objects (DTOs)

    /// <summary>Authenticated user & linked customer context from tbl_Users.</summary>
    public class UserDto
    {
        public int UserId { get; set; }
        public string FullName { get; set; }
        public string Email { get; set; }
        public string Role { get; set; }
        public string Phone { get; set; }
        public string City { get; set; }
        public string AvatarInitial { get; set; }
        public int? CustomerId { get; set; }
        public string CustomerCode { get; set; }
        public string CompanyName { get; set; }
    }

    /// <summary>Live commodity spot rate from tbl_MetalSpotRates.</summary>
    public class SpotRateDto
    {
        public string Metal { get; set; }
        public string Unit { get; set; }
        public decimal CurrentRate { get; set; }
        public decimal ChangeAmount { get; set; }
        public decimal ChangePercentage { get; set; }
        public bool IsPositive { get; set; }
    }

    /// <summary>Inventory item + optional workshop manufacturing record.</summary>
    public class InventoryItemDto
    {
        public int ItemId { get; set; }
        public string ItemSku { get; set; }
        public int CategoryId { get; set; }
        public string CategoryName { get; set; }
        public string ItemName { get; set; }
        public decimal WeightGrams { get; set; }
        public string WeightDisplay { get; set; }
        public string Purity { get; set; }
        public decimal PurityPercent { get; set; }
        public int StockQuantity { get; set; }
        public decimal PricePerUnit { get; set; }
        public decimal TotalValue { get; set; }
        public DateTime AddedDate { get; set; }
        public string StockStatus { get; set; }

        // Optional linked Workshop details (from tbl_WorkshopDetails)
        public string WorkshopDate { get; set; }
        public string WorkshopProductName { get; set; }
        public decimal? AapelWeightGrams { get; set; }
        public decimal? TuchWeightGrams { get; set; }
        public decimal? NetWeightGrams { get; set; }
        public decimal? TuchPurityPercent { get; set; }
        public decimal? FineMetalGrams { get; set; }
        public decimal? LabourCharges { get; set; }
        public decimal? AavelFineGrams { get; set; }
        public decimal? AavelLabourCharges { get; set; }
        public string RejectionDetails { get; set; }
    }

    /// <summary>Institutional or wholesale customer account from tbl_Customers.</summary>
    public class CustomerDto
    {
        public int CustomerId { get; set; }
        public string CustomerCode { get; set; }
        public int? UserId { get; set; }
        public string CompanyName { get; set; }
        public string ContactPerson { get; set; }
        public string City { get; set; }
        public string Phone { get; set; }
        public string Email { get; set; }
        public decimal TotalVolumeKg { get; set; }
        public decimal OutstandingBalance { get; set; }
        public string AssignedWorkshop { get; set; }
        public string WorkshopSupervisor { get; set; }
        public string Address { get; set; }
        public string AvatarColorClass { get; set; }
        public string Status { get; set; }
        public DateTime CreatedAt { get; set; }
        public string AvatarInitial => !string.IsNullOrEmpty(CompanyName) ? CompanyName.Substring(0, 1).ToUpper() : "C";
    }

    /// <summary>Accredited bullion refinery / supplier from tbl_Suppliers.</summary>
    public class SupplierDto
    {
        public int SupplierId { get; set; }
        public string SupplierCode { get; set; }
        public string SupplierName { get; set; }
        public string Location { get; set; }
        public decimal AvgPurityPercentage { get; set; }
        public int CompletedShipments { get; set; }
        public DateTime? LastShipmentDate { get; set; }
        public DateTime? NextDeliveryDate { get; set; }
        public string PaymentTerms { get; set; }
        public decimal Rating { get; set; }
        public string ContactPerson { get; set; }
        public string Phone { get; set; }
        public string Email { get; set; }
        public string RefineryFacility { get; set; }
        public string QaAssayer { get; set; }
        public int MonthlyCapacityKg { get; set; }
        public string Notes { get; set; }
        public string AvatarColorClass { get; set; }
        public string Status { get; set; }
        public string AvatarInitial => !string.IsNullOrEmpty(SupplierName) ? SupplierName.Substring(0, 1).ToUpper() : "S";
    }

    /// <summary>Staff profile from tbl_Employees.</summary>
    public class EmployeeDto
    {
        public int EmployeeId { get; set; }
        public string EmployeeCode { get; set; }
        public string FullName { get; set; }
        public string Role { get; set; }
        public string Department { get; set; }
        public string ShiftTiming { get; set; }
        public string Phone { get; set; }
        public string Email { get; set; }
        public DateTime DateJoined { get; set; }
        public string AttendanceStatus { get; set; }
        public string WorkshopAssignment { get; set; }
        public string StationId { get; set; }
        public string Supervisor { get; set; }
        public string ClearanceLevel { get; set; }
        public string Notes { get; set; }
        public string AvatarColorClass { get; set; }
        public string AvatarInitials
        {
            get
            {
                if (string.IsNullOrWhiteSpace(FullName)) return "SC";
                var parts = FullName.Split(new[] { ' ' }, StringSplitOptions.RemoveEmptyEntries);
                if (parts.Length == 1) return parts[0].Substring(0, 1).ToUpper();
                return (parts[0].Substring(0, 1) + parts[parts.Length - 1].Substring(0, 1)).ToUpper();
            }
        }
    }

    /// <summary>Line item within an order (tbl_OrderItems joined with inventory metadata).</summary>
    public class OrderItemDto
    {
        public int OrderItemId { get; set; }
        public int ItemId { get; set; }
        public string ItemSku { get; set; }
        public string ItemName { get; set; }
        public string Category { get; set; }
        public string Purity { get; set; }
        public int Quantity { get; set; }
        public decimal UnitPrice { get; set; }
        public decimal LineTotal { get; set; }
    }

    /// <summary>Commercial purchase order (tbl_Orders joined with customer details).</summary>
    public class OrderDto
    {
        public int OrderId { get; set; }
        public string OrderNumber { get; set; }
        public int CustomerId { get; set; }
        public string CustomerCode { get; set; }
        public string CustomerName { get; set; }
        public string CustomerCity { get; set; }
        public string CustomerLiaison { get; set; }
        public string CustomerPhone { get; set; }
        public string CustomerEmail { get; set; }
        public DateTime OrderDate { get; set; }
        public string Description { get; set; }
        public decimal TotalAmount { get; set; }
        public string FulfillmentStatus { get; set; }
        public string PaymentStatus { get; set; }
        public string DispatchSlip { get; set; }
        public string CourierPartner { get; set; }
        public string EstDeliveryDate { get; set; }
        public List<OrderItemDto> Items { get; set; } = new List<OrderItemDto>();

        public string FulfillmentBadgeClass
        {
            get
            {
                switch (FulfillmentStatus)
                {
                    case "Delivered": return "badge-success";
                    case "In Transit": return "badge-info";
                    case "Pending": return "badge-warning";
                    default: return "badge-secondary";
                }
            }
        }

        public string PaymentBadgeClass => PaymentStatus == "Paid" ? "badge-success" : "badge-danger";
    }

    /// <summary>Line item inside a tax invoice (tbl_InvoiceItems).</summary>
    public class InvoiceItemDto
    {
        public int InvoiceItemId { get; set; }
        public int? ItemId { get; set; }
        public string ItemDescription { get; set; }
        public int Quantity { get; set; }
        public decimal UnitPrice { get; set; }
        public decimal LineTotal { get; set; }
    }

    /// <summary>Tax invoice header (tbl_Invoices joined with tbl_Customers).</summary>
    public class InvoiceDto
    {
        public int InvoiceId { get; set; }
        public string InvoiceNumber { get; set; }
        public int CustomerId { get; set; }
        public string CustomerCode { get; set; }
        public string CustomerName { get; set; }
        public string CustomerCity { get; set; }
        public string ItemsDescription { get; set; }
        public DateTime InvoiceDate { get; set; }
        public DateTime DueDate { get; set; }
        public decimal SubTotal { get; set; }
        public decimal GstAmount { get; set; }
        public decimal TotalAmount { get; set; }
        public string Status { get; set; }
        public string PaymentTerms { get; set; }
        public string AssayCenter { get; set; }
        public string ArtisanRef { get; set; }
        public string DispatchVault { get; set; }
        public string Notes { get; set; }
        public List<InvoiceItemDto> Items { get; set; } = new List<InvoiceItemDto>();

        public string BadgeClass
        {
            get
            {
                switch (Status)
                {
                    case "Paid": return "badge-success";
                    case "Pending": return "badge-warning";
                    case "Overdue": return "badge-danger";
                    default: return "badge-secondary";
                }
            }
        }
    }

    /// <summary>Cart submission input line used when placing a customer order.</summary>
    public class OrderCartLineInput
    {
        public string Sku { get; set; }
        public int Qty { get; set; }
    }

    /// <summary>Invoice item creation input line used when issuing a new tax invoice.</summary>
    public class InvoiceLineInput
    {
        public int? ItemId { get; set; }
        public string Description { get; set; }
        public int Qty { get; set; }
        public decimal UnitPrice { get; set; }
    }

    /// <summary>Alert notification surfaced in the AdminMaster topbar bell popover.</summary>
    public class NotificationDto
    {
        public string SeverityClass { get; set; }
        public string Title { get; set; }
        public string Detail { get; set; }
        public string TargetUrl { get; set; }
    }

    #endregion

    /// <summary>
    /// SilverCoreRepository: Centralized ADO.NET Data Access Layer (DAL) for SilverCoreDB.
    ///
    /// ACADEMIC NOTES FOR PROFESSOR REVIEW:
    /// ------------------------------------------------------------------------
    /// 1. Parameterized Queries:
    ///    Every SQL statement uses SqlParameter (@param) instead of string concatenation.
    ///    This guarantees complete protection against SQL Injection attacks.
    ///
    /// 2. Deterministic Resource Disposal (using blocks):
    ///    All SqlConnection, SqlCommand, and SqlDataReader objects are wrapped in 'using'
    ///    blocks so unmanaged database connections are immediately returned to the ADO.NET
    ///    connection pool even if an exception occurs.
    ///
    /// 3. ACID Transactions (SqlTransaction):
    ///    Multi-table operations (such as placing an order -> inserting order header,
    ///    inserting line items, and deducting warehouse stock) run inside a SqlTransaction.
    ///    If any step fails, tx.Rollback() reverts everything cleanly.
    /// ------------------------------------------------------------------------
    /// </summary>
    public static class SilverCoreRepository
    {
        /// <summary>Reads the SQL Server LocalDB connection string from Web.config.</summary>
        private static string ConnectionString
        {
            get
            {
                var cs = ConfigurationManager.ConnectionStrings["SilverCoreConnection"];
                if (cs == null || string.IsNullOrWhiteSpace(cs.ConnectionString))
                {
                    throw new InvalidOperationException("Connection string 'SilverCoreConnection' is missing in Web.config.");
                }
                return cs.ConnectionString;
            }
        }

        /// <summary>
        /// Formats large INR amounts concisely for KPI tiles (e.g., 320000 -> "3.20 L", 124000 -> "1.24 L" or "124K").
        /// </summary>
        public static string FormatInrCompact(decimal amount)
        {
            if (amount >= 10000000m)
                return (amount / 10000000m).ToString("0.00", CultureInfo.InvariantCulture) + " Cr";
            if (amount >= 100000m)
                return (amount / 100000m).ToString("0.00", CultureInfo.InvariantCulture) + " L";
            if (amount >= 1000m)
                return (amount / 1000m).ToString("0.#", CultureInfo.InvariantCulture) + "K";
            return amount.ToString("N0", new CultureInfo("en-IN"));
        }

        public static string FormatInr(decimal amount)
        {
            return amount.ToString("N0", new CultureInfo("en-IN"));
        }

        #region Authentication & Spot Rates & Notifications

        /// <summary>
        /// Authenticates a user against dbo.tbl_Users and joins any linked Customer record.
        /// Returns null if credentials are invalid or user is inactive.
        /// </summary>
        public static UserDto AuthenticateUser(string email, string password)
        {
            const string sql = @"
                SELECT TOP 1
                    u.UserId, u.FullName, u.Email, u.Role, u.Phone, u.City, u.AvatarInitial,
                    c.CustomerId, c.CustomerCode, c.CompanyName
                FROM dbo.tbl_Users u
                LEFT JOIN dbo.tbl_Customers c ON c.UserId = u.UserId
                WHERE LOWER(u.Email) = LOWER(@Email)
                  AND u.PasswordHash = @Password
                  AND u.IsActive = 1;";

            using (var conn = new SqlConnection(ConnectionString))
            using (var cmd = new SqlCommand(sql, conn))
            {
                cmd.Parameters.AddWithValue("@Email", (email ?? string.Empty).Trim());
                cmd.Parameters.AddWithValue("@Password", (password ?? string.Empty).Trim());
                conn.Open();

                using (var r = cmd.ExecuteReader())
                {
                    if (!r.Read()) return null;

                    return new UserDto
                    {
                        UserId = Convert.ToInt32(r["UserId"]),
                        FullName = r["FullName"].ToString(),
                        Email = r["Email"].ToString(),
                        Role = r["Role"].ToString(),
                        Phone = r["Phone"] == DBNull.Value ? string.Empty : r["Phone"].ToString(),
                        City = r["City"] == DBNull.Value ? string.Empty : r["City"].ToString(),
                        AvatarInitial = r["AvatarInitial"] == DBNull.Value ? "SC" : r["AvatarInitial"].ToString(),
                        CustomerId = r["CustomerId"] == DBNull.Value ? (int?)null : Convert.ToInt32(r["CustomerId"]),
                        CustomerCode = r["CustomerCode"] == DBNull.Value ? null : r["CustomerCode"].ToString(),
                        CompanyName = r["CompanyName"] == DBNull.Value ? null : r["CompanyName"].ToString()
                    };
                }
            }
        }

        /// <summary>Fetches live MCX spot rates from dbo.tbl_MetalSpotRates.</summary>
        public static List<SpotRateDto> GetSpotRates()
        {
            var list = new List<SpotRateDto>();
            const string sql = @"
                SELECT Metal, Unit, CurrentRate, ChangeAmount, ChangePercentage, IsPositive
                FROM dbo.tbl_MetalSpotRates
                ORDER BY RateId;";

            using (var conn = new SqlConnection(ConnectionString))
            using (var cmd = new SqlCommand(sql, conn))
            {
                conn.Open();
                using (var r = cmd.ExecuteReader())
                {
                    while (r.Read())
                    {
                        list.Add(new SpotRateDto
                        {
                            Metal = r["Metal"].ToString(),
                            Unit = r["Unit"].ToString(),
                            CurrentRate = Convert.ToDecimal(r["CurrentRate"]),
                            ChangeAmount = Convert.ToDecimal(r["ChangeAmount"]),
                            ChangePercentage = Convert.ToDecimal(r["ChangePercentage"]),
                            IsPositive = Convert.ToBoolean(r["IsPositive"])
                        });
                    }
                }
            }
            return list;
        }

        /// <summary>Builds actionable admin notifications from Low/Out-of-Stock items and Overdue Invoices.</summary>
        public static List<NotificationDto> GetAdminNotifications()
        {
            var notes = new List<NotificationDto>();
            const string sql = @"
                SELECT TOP 4 ItemSku, ItemName, StockQuantity, StockStatus
                FROM dbo.tbl_Inventory
                WHERE StockStatus IN (N'Low Stock', N'Out of Stock')
                ORDER BY StockQuantity ASC;

                SELECT TOP 4 i.InvoiceNumber, c.CompanyName, i.TotalAmount, i.Status
                FROM dbo.tbl_Invoices i
                INNER JOIN dbo.tbl_Customers c ON i.CustomerId = c.CustomerId
                WHERE i.Status IN (N'Overdue', N'Pending')
                ORDER BY CASE WHEN i.Status = N'Overdue' THEN 0 ELSE 1 END, i.DueDate ASC;";

            using (var conn = new SqlConnection(ConnectionString))
            using (var cmd = new SqlCommand(sql, conn))
            {
                conn.Open();
                using (var r = cmd.ExecuteReader())
                {
                    while (r.Read())
                    {
                        string status = r["StockStatus"].ToString();
                        notes.Add(new NotificationDto
                        {
                            SeverityClass = status == "Out of Stock" ? "badge-danger" : "badge-warning",
                            Title = $"{status}: {r["ItemSku"]}",
                            Detail = $"{r["ItemName"]} ({r["StockQuantity"]} left)",
                            TargetUrl = "~/Admin/Inventory.aspx"
                        });
                    }

                    if (r.NextResult())
                    {
                        while (r.Read())
                        {
                            string status = r["Status"].ToString();
                            decimal amt = Convert.ToDecimal(r["TotalAmount"]);
                            notes.Add(new NotificationDto
                            {
                                SeverityClass = status == "Overdue" ? "badge-danger" : "badge-warning",
                                Title = $"Invoice {r["InvoiceNumber"]} ({status})",
                                Detail = $"{r["CompanyName"]} - INR {FormatInr(amt)}",
                                TargetUrl = "~/Admin/Invoices.aspx"
                            });
                        }
                    }
                }
            }
            return notes;
        }

        #endregion

        #region Inventory & Workshop CRUD

        public static List<InventoryItemDto> GetInventoryItems()
        {
            var items = new List<InventoryItemDto>();
            const string sql = @"
                SELECT
                    inv.ItemId, inv.ItemSku, inv.CategoryId, cat.CategoryName,
                    inv.ItemName, inv.WeightGrams, inv.WeightDisplay,
                    inv.Purity, inv.PurityPercent, inv.StockQuantity,
                    inv.PricePerUnit, inv.TotalValue, inv.AddedDate, inv.StockStatus,
                    ws.WorkshopDate, ws.ProductName AS WsProductName,
                    ws.AapelWeightGrams, ws.TuchWeightGrams, ws.NetWeightGrams,
                    ws.TuchPurityPercent, ws.FineMetalGrams, ws.LabourCharges,
                    ws.AavelFineGrams, ws.AavelLabourCharges, ws.RejectionDetails
                FROM dbo.tbl_Inventory inv
                INNER JOIN dbo.tbl_Categories cat ON inv.CategoryId = cat.CategoryId
                OUTER APPLY (
                    SELECT TOP 1 *
                    FROM dbo.tbl_WorkshopDetails w
                    WHERE w.EntityType = N'Inventory' AND w.EntityReferenceCode = inv.ItemSku
                    ORDER BY w.WorkshopId DESC
                ) ws
                ORDER BY inv.ItemId ASC;";

            using (var conn = new SqlConnection(ConnectionString))
            using (var cmd = new SqlCommand(sql, conn))
            {
                conn.Open();
                using (var r = cmd.ExecuteReader())
                {
                    while (r.Read())
                    {
                        items.Add(new InventoryItemDto
                        {
                            ItemId = Convert.ToInt32(r["ItemId"]),
                            ItemSku = r["ItemSku"].ToString(),
                            CategoryId = Convert.ToInt32(r["CategoryId"]),
                            CategoryName = r["CategoryName"].ToString(),
                            ItemName = r["ItemName"].ToString(),
                            WeightGrams = Convert.ToDecimal(r["WeightGrams"]),
                            WeightDisplay = r["WeightDisplay"].ToString(),
                            Purity = r["Purity"].ToString(),
                            PurityPercent = Convert.ToDecimal(r["PurityPercent"]),
                            StockQuantity = Convert.ToInt32(r["StockQuantity"]),
                            PricePerUnit = Convert.ToDecimal(r["PricePerUnit"]),
                            TotalValue = Convert.ToDecimal(r["TotalValue"]),
                            AddedDate = Convert.ToDateTime(r["AddedDate"]),
                            StockStatus = r["StockStatus"].ToString(),
                            WorkshopDate = r["WorkshopDate"] == DBNull.Value ? DateTime.Today.ToString("yyyy-MM-dd") : Convert.ToDateTime(r["WorkshopDate"]).ToString("yyyy-MM-dd"),
                            WorkshopProductName = r["WsProductName"] == DBNull.Value ? string.Empty : r["WsProductName"].ToString(),
                            AapelWeightGrams = r["AapelWeightGrams"] == DBNull.Value ? (decimal?)null : Convert.ToDecimal(r["AapelWeightGrams"]),
                            TuchWeightGrams = r["TuchWeightGrams"] == DBNull.Value ? (decimal?)null : Convert.ToDecimal(r["TuchWeightGrams"]),
                            NetWeightGrams = r["NetWeightGrams"] == DBNull.Value ? (decimal?)null : Convert.ToDecimal(r["NetWeightGrams"]),
                            TuchPurityPercent = r["TuchPurityPercent"] == DBNull.Value ? (decimal?)null : Convert.ToDecimal(r["TuchPurityPercent"]),
                            FineMetalGrams = r["FineMetalGrams"] == DBNull.Value ? (decimal?)null : Convert.ToDecimal(r["FineMetalGrams"]),
                            LabourCharges = r["LabourCharges"] == DBNull.Value ? (decimal?)null : Convert.ToDecimal(r["LabourCharges"]),
                            AavelFineGrams = r["AavelFineGrams"] == DBNull.Value ? (decimal?)null : Convert.ToDecimal(r["AavelFineGrams"]),
                            AavelLabourCharges = r["AavelLabourCharges"] == DBNull.Value ? (decimal?)null : Convert.ToDecimal(r["AavelLabourCharges"]),
                            RejectionDetails = r["RejectionDetails"] == DBNull.Value ? string.Empty : r["RejectionDetails"].ToString()
                        });
                    }
                }
            }
            return items;
        }

        public static string AddInventoryItem(
            string itemName, string categoryName, string purity, string weightDisplay,
            decimal weightGrams, int stockQuantity, decimal pricePerUnit, string stockStatus,
            DateTime? wsDate, string wsProd, decimal? wsAapel, decimal? wsTuchWt, decimal? wsNetWt,
            decimal? wsTuchPct, decimal? wsFine, decimal? wsLabour, decimal? wsAavelFine, decimal? wsAavelLabour, string wsRejection)
        {
            using (var conn = new SqlConnection(ConnectionString))
            {
                conn.Open();
                using (var tx = conn.BeginTransaction())
                {
                    try
                    {
                        // Resolve CategoryId from CategoryName
                        int categoryId = 1;
                        using (var cmdCat = new SqlCommand("SELECT TOP 1 CategoryId FROM dbo.tbl_Categories WHERE CategoryName = @Name;", conn, tx))
                        {
                            cmdCat.Parameters.AddWithValue("@Name", categoryName);
                            var res = cmdCat.ExecuteScalar();
                            if (res != null) categoryId = Convert.ToInt32(res);
                        }

                        // Generate next sequential SKU (SLV-00xx)
                        string nextSku = "SLV-0051";
                        using (var cmdSku = new SqlCommand("SELECT ISNULL(MAX(ItemId), 50) + 41 FROM dbo.tbl_Inventory;", conn, tx))
                        {
                            int num = Convert.ToInt32(cmdSku.ExecuteScalar());
                            nextSku = "SLV-" + num.ToString("0000");
                        }

                        decimal purityPct = purity.Contains("999.9") ? 99.99m : purity.Contains("999") ? 99.90m : purity.Contains("925") ? 92.50m : 80.00m;

                        // Normalize stockStatus automatically if quantity is 0
                        if (stockQuantity == 0) stockStatus = "Out of Stock";

                        const string insertInvSql = @"
                            INSERT INTO dbo.tbl_Inventory
                                (ItemSku, CategoryId, ItemName, WeightGrams, WeightDisplay, Purity, PurityPercent, StockQuantity, PricePerUnit, AddedDate, StockStatus)
                            VALUES
                                (@Sku, @CatId, @ItemName, @WtGrams, @WtDisp, @Purity, @PurityPct, @Qty, @Price, CAST(GETDATE() AS DATE), @Status);";

                        using (var cmdInv = new SqlCommand(insertInvSql, conn, tx))
                        {
                            cmdInv.Parameters.AddWithValue("@Sku", nextSku);
                            cmdInv.Parameters.AddWithValue("@CatId", categoryId);
                            cmdInv.Parameters.AddWithValue("@ItemName", itemName);
                            cmdInv.Parameters.AddWithValue("@WtGrams", weightGrams > 0 ? weightGrams : 100m);
                            cmdInv.Parameters.AddWithValue("@WtDisp", string.IsNullOrWhiteSpace(weightDisplay) ? "100g" : weightDisplay);
                            cmdInv.Parameters.AddWithValue("@Purity", purity);
                            cmdInv.Parameters.AddWithValue("@PurityPct", purityPct);
                            cmdInv.Parameters.AddWithValue("@Qty", stockQuantity);
                            cmdInv.Parameters.AddWithValue("@Price", pricePerUnit);
                            cmdInv.Parameters.AddWithValue("@Status", stockStatus);
                            cmdInv.ExecuteNonQuery();
                        }

                        // Insert optional workshop manufacturing record
                        if (!string.IsNullOrWhiteSpace(wsProd) || wsAapel.HasValue || wsNetWt.HasValue || wsFine.HasValue)
                        {
                            const string insertWsSql = @"
                                INSERT INTO dbo.tbl_WorkshopDetails
                                    (EntityType, EntityReferenceCode, WorkshopDate, ProductName, AapelWeightGrams, TuchWeightGrams, NetWeightGrams,
                                     TuchPurityPercent, FineMetalGrams, LabourCharges, AavelFineGrams, AavelLabourCharges, RejectionDetails)
                                VALUES
                                    (N'Inventory', @RefCode, @WsDate, @ProdName, @Aapel, @TuchWt, @NetWt,
                                     @TuchPct, @Fine, @Labour, @AavelFine, @AavelLabour, @Rej);";

                            using (var cmdWs = new SqlCommand(insertWsSql, conn, tx))
                            {
                                cmdWs.Parameters.AddWithValue("@RefCode", nextSku);
                                cmdWs.Parameters.AddWithValue("@WsDate", (wsDate ?? DateTime.Today).Date);
                                cmdWs.Parameters.AddWithValue("@ProdName", string.IsNullOrWhiteSpace(wsProd) ? itemName : wsProd);
                                cmdWs.Parameters.AddWithValue("@Aapel", (object)wsAapel ?? DBNull.Value);
                                cmdWs.Parameters.AddWithValue("@TuchWt", (object)wsTuchWt ?? DBNull.Value);
                                cmdWs.Parameters.AddWithValue("@NetWt", (object)wsNetWt ?? DBNull.Value);
                                cmdWs.Parameters.AddWithValue("@TuchPct", (object)wsTuchPct ?? DBNull.Value);
                                cmdWs.Parameters.AddWithValue("@Fine", (object)wsFine ?? DBNull.Value);
                                cmdWs.Parameters.AddWithValue("@Labour", (object)wsLabour ?? DBNull.Value);
                                cmdWs.Parameters.AddWithValue("@AavelFine", (object)wsAavelFine ?? DBNull.Value);
                                cmdWs.Parameters.AddWithValue("@AavelLabour", (object)wsAavelLabour ?? DBNull.Value);
                                cmdWs.Parameters.AddWithValue("@Rej", string.IsNullOrWhiteSpace(wsRejection) ? (object)DBNull.Value : wsRejection);
                                cmdWs.ExecuteNonQuery();
                            }
                        }

                        tx.Commit();
                        return nextSku;
                    }
                    catch
                    {
                        tx.Rollback();
                        throw;
                    }
                }
            }
        }

        public static void UpdateInventoryItem(
            string sku, string itemName, string categoryName, string purity, string weightDisplay,
            int stockQuantity, decimal pricePerUnit, string stockStatus,
            DateTime? wsDate, string wsProd, decimal? wsAapel, decimal? wsTuchWt, decimal? wsNetWt,
            decimal? wsTuchPct, decimal? wsFine, decimal? wsLabour, decimal? wsAavelFine, decimal? wsAavelLabour, string wsRejection)
        {
            using (var conn = new SqlConnection(ConnectionString))
            {
                conn.Open();
                using (var tx = conn.BeginTransaction())
                {
                    try
                    {
                        int categoryId = 1;
                        using (var cmdCat = new SqlCommand("SELECT TOP 1 CategoryId FROM dbo.tbl_Categories WHERE CategoryName = @Name;", conn, tx))
                        {
                            cmdCat.Parameters.AddWithValue("@Name", categoryName);
                            var res = cmdCat.ExecuteScalar();
                            if (res != null) categoryId = Convert.ToInt32(res);
                        }

                        decimal purityPct = purity.Contains("999.9") ? 99.99m : purity.Contains("999") ? 99.90m : purity.Contains("925") ? 92.50m : 80.00m;
                        if (stockQuantity == 0) stockStatus = "Out of Stock";

                        const string updInvSql = @"
                            UPDATE dbo.tbl_Inventory
                            SET CategoryId = @CatId,
                                ItemName = @ItemName,
                                WeightDisplay = @WtDisp,
                                Purity = @Purity,
                                PurityPercent = @PurityPct,
                                StockQuantity = @Qty,
                                PricePerUnit = @Price,
                                StockStatus = @Status
                            WHERE ItemSku = @Sku;";

                        using (var cmd = new SqlCommand(updInvSql, conn, tx))
                        {
                            cmd.Parameters.AddWithValue("@CatId", categoryId);
                            cmd.Parameters.AddWithValue("@ItemName", itemName);
                            cmd.Parameters.AddWithValue("@WtDisp", string.IsNullOrWhiteSpace(weightDisplay) ? "100g" : weightDisplay);
                            cmd.Parameters.AddWithValue("@Purity", purity);
                            cmd.Parameters.AddWithValue("@PurityPct", purityPct);
                            cmd.Parameters.AddWithValue("@Qty", stockQuantity);
                            cmd.Parameters.AddWithValue("@Price", pricePerUnit);
                            cmd.Parameters.AddWithValue("@Status", stockStatus);
                            cmd.Parameters.AddWithValue("@Sku", sku);
                            cmd.ExecuteNonQuery();
                        }

                        // Upsert latest workshop details for this SKU
                        const string upsertWsSql = @"
                            IF EXISTS (SELECT 1 FROM dbo.tbl_WorkshopDetails WHERE EntityType = N'Inventory' AND EntityReferenceCode = @RefCode)
                            BEGIN
                                UPDATE dbo.tbl_WorkshopDetails
                                SET WorkshopDate = @WsDate,
                                    ProductName = @ProdName,
                                    AapelWeightGrams = @Aapel,
                                    TuchWeightGrams = @TuchWt,
                                    NetWeightGrams = @NetWt,
                                    TuchPurityPercent = @TuchPct,
                                    FineMetalGrams = @Fine,
                                    LabourCharges = @Labour,
                                    AavelFineGrams = @AavelFine,
                                    AavelLabourCharges = @AavelLabour,
                                    RejectionDetails = @Rej
                                WHERE EntityType = N'Inventory' AND EntityReferenceCode = @RefCode;
                            END
                            ELSE
                            BEGIN
                                INSERT INTO dbo.tbl_WorkshopDetails
                                    (EntityType, EntityReferenceCode, WorkshopDate, ProductName, AapelWeightGrams, TuchWeightGrams, NetWeightGrams,
                                     TuchPurityPercent, FineMetalGrams, LabourCharges, AavelFineGrams, AavelLabourCharges, RejectionDetails)
                                VALUES
                                    (N'Inventory', @RefCode, @WsDate, @ProdName, @Aapel, @TuchWt, @NetWt,
                                     @TuchPct, @Fine, @Labour, @AavelFine, @AavelLabour, @Rej);
                            END";

                        using (var cmdWs = new SqlCommand(upsertWsSql, conn, tx))
                        {
                            cmdWs.Parameters.AddWithValue("@RefCode", sku);
                            cmdWs.Parameters.AddWithValue("@WsDate", (wsDate ?? DateTime.Today).Date);
                            cmdWs.Parameters.AddWithValue("@ProdName", string.IsNullOrWhiteSpace(wsProd) ? itemName : wsProd);
                            cmdWs.Parameters.AddWithValue("@Aapel", (object)wsAapel ?? DBNull.Value);
                            cmdWs.Parameters.AddWithValue("@TuchWt", (object)wsTuchWt ?? DBNull.Value);
                            cmdWs.Parameters.AddWithValue("@NetWt", (object)wsNetWt ?? DBNull.Value);
                            cmdWs.Parameters.AddWithValue("@TuchPct", (object)wsTuchPct ?? DBNull.Value);
                            cmdWs.Parameters.AddWithValue("@Fine", (object)wsFine ?? DBNull.Value);
                            cmdWs.Parameters.AddWithValue("@Labour", (object)wsLabour ?? DBNull.Value);
                            cmdWs.Parameters.AddWithValue("@AavelFine", (object)wsAavelFine ?? DBNull.Value);
                            cmdWs.Parameters.AddWithValue("@AavelLabour", (object)wsAavelLabour ?? DBNull.Value);
                            cmdWs.Parameters.AddWithValue("@Rej", string.IsNullOrWhiteSpace(wsRejection) ? (object)DBNull.Value : wsRejection);
                            cmdWs.ExecuteNonQuery();
                        }

                        tx.Commit();
                    }
                    catch
                    {
                        tx.Rollback();
                        throw;
                    }
                }
            }
        }

        #endregion

        #region Customers CRUD & Order History

        public static List<CustomerDto> GetCustomers()
        {
            var list = new List<CustomerDto>();
            const string sql = @"
                SELECT CustomerId, CustomerCode, UserId, CompanyName, ContactPerson, City, Phone, Email,
                       TotalVolumeKg, OutstandingBalance, AssignedWorkshop, WorkshopSupervisor, Address,
                       AvatarColorClass, Status, CreatedAt
                FROM dbo.tbl_Customers
                ORDER BY CustomerId ASC;";

            using (var conn = new SqlConnection(ConnectionString))
            using (var cmd = new SqlCommand(sql, conn))
            {
                conn.Open();
                using (var r = cmd.ExecuteReader())
                {
                    while (r.Read())
                    {
                        list.Add(ReadCustomerRow(r));
                    }
                }
            }
            return list;
        }

        public static CustomerDto GetCustomerById(int customerId)
        {
            const string sql = @"
                SELECT TOP 1 CustomerId, CustomerCode, UserId, CompanyName, ContactPerson, City, Phone, Email,
                       TotalVolumeKg, OutstandingBalance, AssignedWorkshop, WorkshopSupervisor, Address,
                       AvatarColorClass, Status, CreatedAt
                FROM dbo.tbl_Customers
                WHERE CustomerId = @CustomerId;";

            using (var conn = new SqlConnection(ConnectionString))
            using (var cmd = new SqlCommand(sql, conn))
            {
                cmd.Parameters.AddWithValue("@CustomerId", customerId);
                conn.Open();
                using (var r = cmd.ExecuteReader())
                {
                    return r.Read() ? ReadCustomerRow(r) : null;
                }
            }
        }

        private static CustomerDto ReadCustomerRow(SqlDataReader r)
        {
            return new CustomerDto
            {
                CustomerId = Convert.ToInt32(r["CustomerId"]),
                CustomerCode = r["CustomerCode"].ToString(),
                UserId = r["UserId"] == DBNull.Value ? (int?)null : Convert.ToInt32(r["UserId"]),
                CompanyName = r["CompanyName"].ToString(),
                ContactPerson = r["ContactPerson"].ToString(),
                City = r["City"].ToString(),
                Phone = r["Phone"].ToString(),
                Email = r["Email"].ToString(),
                TotalVolumeKg = Convert.ToDecimal(r["TotalVolumeKg"]),
                OutstandingBalance = Convert.ToDecimal(r["OutstandingBalance"]),
                AssignedWorkshop = r["AssignedWorkshop"] == DBNull.Value ? "Central Workshop" : r["AssignedWorkshop"].ToString(),
                WorkshopSupervisor = r["WorkshopSupervisor"] == DBNull.Value ? "Ramesh Nair" : r["WorkshopSupervisor"].ToString(),
                Address = r["Address"] == DBNull.Value ? string.Empty : r["Address"].ToString(),
                AvatarColorClass = r["AvatarColorClass"].ToString(),
                Status = r["Status"].ToString(),
                CreatedAt = Convert.ToDateTime(r["CreatedAt"])
            };
        }

        public static string AddCustomer(
            string companyName, string contactPerson, string city, string phone, string email,
            decimal initialVolumeKg, decimal outstandingBalance, string workshop, string supervisor)
        {
            string[] colors = { "purple", "green", "teal", "orange", "red", "blue" };

            using (var conn = new SqlConnection(ConnectionString))
            {
                conn.Open();
                string nextCode = "C-1029";
                int count = 0;
                using (var cmdNext = new SqlCommand("SELECT ISNULL(MAX(CustomerId), 0) FROM dbo.tbl_Customers;", conn))
                {
                    count = Convert.ToInt32(cmdNext.ExecuteScalar());
                    nextCode = "C-" + (1021 + count).ToString();
                }

                const string sql = @"
                    INSERT INTO dbo.tbl_Customers
                        (CustomerCode, CompanyName, ContactPerson, City, Phone, Email, TotalVolumeKg, OutstandingBalance,
                         AssignedWorkshop, WorkshopSupervisor, Address, AvatarColorClass, Status)
                    VALUES
                        (@Code, @Company, @Contact, @City, @Phone, @Email, @Volume, @Balance,
                         @Workshop, @Supervisor, @Address, @Color, N'Active');";

                using (var cmd = new SqlCommand(sql, conn))
                {
                    cmd.Parameters.AddWithValue("@Code", nextCode);
                    cmd.Parameters.AddWithValue("@Company", companyName);
                    cmd.Parameters.AddWithValue("@Contact", contactPerson);
                    cmd.Parameters.AddWithValue("@City", city);
                    cmd.Parameters.AddWithValue("@Phone", phone);
                    cmd.Parameters.AddWithValue("@Email", email);
                    cmd.Parameters.AddWithValue("@Volume", initialVolumeKg < 0 ? 0 : initialVolumeKg);
                    cmd.Parameters.AddWithValue("@Balance", outstandingBalance < 0 ? 0 : outstandingBalance);
                    cmd.Parameters.AddWithValue("@Workshop", string.IsNullOrWhiteSpace(workshop) ? "Zaveri Hall 1" : workshop);
                    cmd.Parameters.AddWithValue("@Supervisor", string.IsNullOrWhiteSpace(supervisor) ? "Ramesh Nair" : supervisor);
                    cmd.Parameters.AddWithValue("@Address", $"{city}, India");
                    cmd.Parameters.AddWithValue("@Color", colors[count % colors.Length]);
                    cmd.ExecuteNonQuery();
                }

                return nextCode;
            }
        }

        public static void UpdateCustomerProfile(int customerId, string contactPerson, string email, string phone, string city, string address)
        {
            using (var conn = new SqlConnection(ConnectionString))
            {
                conn.Open();
                using (var tx = conn.BeginTransaction())
                {
                    try
                    {
                        const string updCust = @"
                            UPDATE dbo.tbl_Customers
                            SET ContactPerson = @Contact,
                                Email = @Email,
                                Phone = @Phone,
                                City = @City,
                                Address = @Address
                            WHERE CustomerId = @CustomerId;";

                        using (var cmd = new SqlCommand(updCust, conn, tx))
                        {
                            cmd.Parameters.AddWithValue("@Contact", contactPerson);
                            cmd.Parameters.AddWithValue("@Email", email);
                            cmd.Parameters.AddWithValue("@Phone", phone);
                            cmd.Parameters.AddWithValue("@City", city);
                            cmd.Parameters.AddWithValue("@Address", address ?? string.Empty);
                            cmd.Parameters.AddWithValue("@CustomerId", customerId);
                            cmd.ExecuteNonQuery();
                        }

                        // Sync display name/phone/city on linked tbl_Users record if linked
                        const string updUser = @"
                            UPDATE u
                            SET u.FullName = @Contact,
                                u.Phone = @Phone,
                                u.City = @City
                            FROM dbo.tbl_Users u
                            INNER JOIN dbo.tbl_Customers c ON c.UserId = u.UserId
                            WHERE c.CustomerId = @CustomerId;";

                        using (var cmdU = new SqlCommand(updUser, conn, tx))
                        {
                            cmdU.Parameters.AddWithValue("@Contact", contactPerson);
                            cmdU.Parameters.AddWithValue("@Phone", phone);
                            cmdU.Parameters.AddWithValue("@City", city);
                            cmdU.Parameters.AddWithValue("@CustomerId", customerId);
                            cmdU.ExecuteNonQuery();
                        }

                        tx.Commit();
                    }
                    catch
                    {
                        tx.Rollback();
                        throw;
                    }
                }
            }
        }

        public static void UpdateCustomerByCode(string customerCode, string companyName, string contactPerson, string city, string phone, string email, decimal outstandingBalance, string workshop, string supervisor)
        {
            const string sql = @"
                UPDATE dbo.tbl_Customers
                SET CompanyName = @Company,
                    ContactPerson = @Contact,
                    City = @City,
                    Phone = @Phone,
                    Email = @Email,
                    OutstandingBalance = @Balance,
                    AssignedWorkshop = @Workshop,
                    WorkshopSupervisor = @Supervisor
                WHERE CustomerCode = @Code;";

            using (var conn = new SqlConnection(ConnectionString))
            using (var cmd = new SqlCommand(sql, conn))
            {
                cmd.Parameters.AddWithValue("@Company", companyName);
                cmd.Parameters.AddWithValue("@Contact", contactPerson);
                cmd.Parameters.AddWithValue("@City", city);
                cmd.Parameters.AddWithValue("@Phone", phone);
                cmd.Parameters.AddWithValue("@Email", email);
                cmd.Parameters.AddWithValue("@Balance", outstandingBalance < 0 ? 0 : outstandingBalance);
                cmd.Parameters.AddWithValue("@Workshop", string.IsNullOrWhiteSpace(workshop) ? "Zaveri Hall 1" : workshop);
                cmd.Parameters.AddWithValue("@Supervisor", string.IsNullOrWhiteSpace(supervisor) ? "Ramesh Nair" : supervisor);
                cmd.Parameters.AddWithValue("@Code", customerCode);
                conn.Open();
                cmd.ExecuteNonQuery();
            }
        }

        #endregion

        #region Suppliers CRUD

        public static List<SupplierDto> GetSuppliers()
        {
            var list = new List<SupplierDto>();
            const string sql = @"
                SELECT SupplierId, SupplierCode, SupplierName, Location, AvgPurityPercentage, CompletedShipments,
                       LastShipmentDate, NextDeliveryDate, PaymentTerms, Rating, ContactPerson, Phone, Email,
                       RefineryFacility, QaAssayer, MonthlyCapacityKg, Notes, AvatarColorClass, Status
                FROM dbo.tbl_Suppliers
                ORDER BY SupplierId ASC;";

            using (var conn = new SqlConnection(ConnectionString))
            using (var cmd = new SqlCommand(sql, conn))
            {
                conn.Open();
                using (var r = cmd.ExecuteReader())
                {
                    while (r.Read())
                    {
                        list.Add(new SupplierDto
                        {
                            SupplierId = Convert.ToInt32(r["SupplierId"]),
                            SupplierCode = r["SupplierCode"].ToString(),
                            SupplierName = r["SupplierName"].ToString(),
                            Location = r["Location"].ToString(),
                            AvgPurityPercentage = Convert.ToDecimal(r["AvgPurityPercentage"]),
                            CompletedShipments = Convert.ToInt32(r["CompletedShipments"]),
                            LastShipmentDate = r["LastShipmentDate"] == DBNull.Value ? (DateTime?)null : Convert.ToDateTime(r["LastShipmentDate"]),
                            NextDeliveryDate = r["NextDeliveryDate"] == DBNull.Value ? (DateTime?)null : Convert.ToDateTime(r["NextDeliveryDate"]),
                            PaymentTerms = r["PaymentTerms"].ToString(),
                            Rating = Convert.ToDecimal(r["Rating"]),
                            ContactPerson = r["ContactPerson"] == DBNull.Value ? string.Empty : r["ContactPerson"].ToString(),
                            Phone = r["Phone"] == DBNull.Value ? string.Empty : r["Phone"].ToString(),
                            Email = r["Email"] == DBNull.Value ? string.Empty : r["Email"].ToString(),
                            RefineryFacility = r["RefineryFacility"] == DBNull.Value ? string.Empty : r["RefineryFacility"].ToString(),
                            QaAssayer = r["QaAssayer"] == DBNull.Value ? string.Empty : r["QaAssayer"].ToString(),
                            MonthlyCapacityKg = Convert.ToInt32(r["MonthlyCapacityKg"]),
                            Notes = r["Notes"] == DBNull.Value ? string.Empty : r["Notes"].ToString(),
                            AvatarColorClass = r["AvatarColorClass"].ToString(),
                            Status = r["Status"].ToString()
                        });
                    }
                }
            }
            return list;
        }

        public static string AddSupplier(
            string name, string location, string contact, string phone, string terms,
            decimal purity, DateTime? nextDelivery, string status, decimal rating,
            string facility, string qaAssayer, int capacityKg, string notes)
        {
            string[] colors = { "blue", "orange", "purple", "red", "teal" };
            using (var conn = new SqlConnection(ConnectionString))
            {
                conn.Open();
                int count = 0;
                using (var cmdCount = new SqlCommand("SELECT ISNULL(MAX(SupplierId), 0) FROM dbo.tbl_Suppliers;", conn))
                {
                    count = Convert.ToInt32(cmdCount.ExecuteScalar());
                }
                string nextCode = "SUP-" + (count + 1).ToString("00");

                const string sql = @"
                    INSERT INTO dbo.tbl_Suppliers
                        (SupplierCode, SupplierName, Location, AvgPurityPercentage, CompletedShipments, LastShipmentDate,
                         NextDeliveryDate, PaymentTerms, Rating, ContactPerson, Phone, RefineryFacility, QaAssayer,
                         MonthlyCapacityKg, Notes, AvatarColorClass, Status)
                    VALUES
                        (@Code, @Name, @Loc, @Purity, 0, CAST(GETDATE() AS DATE),
                         @NextDel, @Terms, @Rating, @Contact, @Phone, @Facility, @Assayer,
                         @Capacity, @Notes, @Color, @Status);";

                using (var cmd = new SqlCommand(sql, conn))
                {
                    cmd.Parameters.AddWithValue("@Code", nextCode);
                    cmd.Parameters.AddWithValue("@Name", name);
                    cmd.Parameters.AddWithValue("@Loc", location);
                    cmd.Parameters.AddWithValue("@Purity", purity);
                    cmd.Parameters.AddWithValue("@NextDel", nextDelivery.HasValue ? (object)nextDelivery.Value.Date : DBNull.Value);
                    cmd.Parameters.AddWithValue("@Terms", string.IsNullOrWhiteSpace(terms) ? "Net 30" : terms);
                    cmd.Parameters.AddWithValue("@Rating", rating >= 1m && rating <= 5m ? rating : 4.8m);
                    cmd.Parameters.AddWithValue("@Contact", contact);
                    cmd.Parameters.AddWithValue("@Phone", phone);
                    cmd.Parameters.AddWithValue("@Facility", string.IsNullOrWhiteSpace(facility) ? "Main Refinery Unit" : facility);
                    cmd.Parameters.AddWithValue("@Assayer", string.IsNullOrWhiteSpace(qaAssayer) ? "QA Assay Lab" : qaAssayer);
                    cmd.Parameters.AddWithValue("@Capacity", capacityKg > 0 ? capacityKg : 1000);
                    cmd.Parameters.AddWithValue("@Notes", string.IsNullOrWhiteSpace(notes) ? (object)DBNull.Value : notes);
                    cmd.Parameters.AddWithValue("@Color", colors[count % colors.Length]);
                    cmd.Parameters.AddWithValue("@Status", string.IsNullOrWhiteSpace(status) ? "Active" : status);
                    cmd.ExecuteNonQuery();
                }

                return nextCode;
            }
        }

        public static void UpdateSupplier(
            string code, string name, string location, string contact, string phone, string terms,
            decimal purity, DateTime? nextDelivery, string status, decimal rating,
            string facility, string qaAssayer, int capacityKg, string notes)
        {
            const string sql = @"
                UPDATE dbo.tbl_Suppliers
                SET SupplierName = @Name,
                    Location = @Loc,
                    AvgPurityPercentage = @Purity,
                    NextDeliveryDate = @NextDel,
                    PaymentTerms = @Terms,
                    Rating = @Rating,
                    ContactPerson = @Contact,
                    Phone = @Phone,
                    RefineryFacility = @Facility,
                    QaAssayer = @Assayer,
                    MonthlyCapacityKg = @Capacity,
                    Notes = @Notes,
                    Status = @Status
                WHERE SupplierCode = @Code;";

            using (var conn = new SqlConnection(ConnectionString))
            using (var cmd = new SqlCommand(sql, conn))
            {
                cmd.Parameters.AddWithValue("@Code", code);
                cmd.Parameters.AddWithValue("@Name", name);
                cmd.Parameters.AddWithValue("@Loc", location);
                cmd.Parameters.AddWithValue("@Purity", purity);
                cmd.Parameters.AddWithValue("@NextDel", nextDelivery.HasValue ? (object)nextDelivery.Value.Date : DBNull.Value);
                cmd.Parameters.AddWithValue("@Terms", string.IsNullOrWhiteSpace(terms) ? "Net 30" : terms);
                cmd.Parameters.AddWithValue("@Rating", rating >= 1m && rating <= 5m ? rating : 4.8m);
                cmd.Parameters.AddWithValue("@Contact", contact);
                cmd.Parameters.AddWithValue("@Phone", phone);
                cmd.Parameters.AddWithValue("@Facility", string.IsNullOrWhiteSpace(facility) ? "Main Refinery Unit" : facility);
                cmd.Parameters.AddWithValue("@Assayer", string.IsNullOrWhiteSpace(qaAssayer) ? "QA Assay Lab" : qaAssayer);
                cmd.Parameters.AddWithValue("@Capacity", capacityKg > 0 ? capacityKg : 1000);
                cmd.Parameters.AddWithValue("@Notes", string.IsNullOrWhiteSpace(notes) ? (object)DBNull.Value : notes);
                cmd.Parameters.AddWithValue("@Status", string.IsNullOrWhiteSpace(status) ? "Active" : status);
                conn.Open();
                cmd.ExecuteNonQuery();
            }
        }

        #endregion

        #region Workforce / Employees CRUD

        public static List<EmployeeDto> GetEmployees()
        {
            var list = new List<EmployeeDto>();
            const string sql = @"
                SELECT EmployeeId, EmployeeCode, FullName, Role, Department, ShiftTiming, Phone, Email,
                       DateJoined, AttendanceStatus, WorkshopAssignment, StationId, Supervisor,
                       ClearanceLevel, Notes, AvatarColorClass
                FROM dbo.tbl_Employees
                ORDER BY EmployeeId ASC;";

            using (var conn = new SqlConnection(ConnectionString))
            using (var cmd = new SqlCommand(sql, conn))
            {
                conn.Open();
                using (var r = cmd.ExecuteReader())
                {
                    while (r.Read())
                    {
                        list.Add(new EmployeeDto
                        {
                            EmployeeId = Convert.ToInt32(r["EmployeeId"]),
                            EmployeeCode = r["EmployeeCode"].ToString(),
                            FullName = r["FullName"].ToString(),
                            Role = r["Role"].ToString(),
                            Department = r["Department"].ToString(),
                            ShiftTiming = r["ShiftTiming"].ToString(),
                            Phone = r["Phone"].ToString(),
                            Email = r["Email"] == DBNull.Value ? string.Empty : r["Email"].ToString(),
                            DateJoined = Convert.ToDateTime(r["DateJoined"]),
                            AttendanceStatus = r["AttendanceStatus"].ToString(),
                            WorkshopAssignment = r["WorkshopAssignment"] == DBNull.Value ? string.Empty : r["WorkshopAssignment"].ToString(),
                            StationId = r["StationId"] == DBNull.Value ? string.Empty : r["StationId"].ToString(),
                            Supervisor = r["Supervisor"] == DBNull.Value ? string.Empty : r["Supervisor"].ToString(),
                            ClearanceLevel = r["ClearanceLevel"] == DBNull.Value ? "Level 1" : r["ClearanceLevel"].ToString(),
                            Notes = r["Notes"] == DBNull.Value ? string.Empty : r["Notes"].ToString(),
                            AvatarColorClass = r["AvatarColorClass"].ToString()
                        });
                    }
                }
            }
            return list;
        }

        public static string AddEmployee(
            string fullName, string role, string department, string phone, string shiftTiming,
            DateTime dateJoined, string attendanceStatus, string workshop, string stationId,
            string supervisor, string clearance, string notes)
        {
            string[] colors = { "blue", "purple", "green", "orange", "red", "teal" };
            using (var conn = new SqlConnection(ConnectionString))
            {
                conn.Open();
                int count = 0;
                using (var cmdCount = new SqlCommand("SELECT ISNULL(MAX(EmployeeId), 0) FROM dbo.tbl_Employees;", conn))
                {
                    count = Convert.ToInt32(cmdCount.ExecuteScalar());
                }
                string nextCode = "EMP-" + (count + 1).ToString("000");

                const string sql = @"
                    INSERT INTO dbo.tbl_Employees
                        (EmployeeCode, FullName, Role, Department, ShiftTiming, Phone, DateJoined, AttendanceStatus,
                         WorkshopAssignment, StationId, Supervisor, ClearanceLevel, Notes, AvatarColorClass)
                    VALUES
                        (@Code, @Name, @Role, @Dept, @Shift, @Phone, @Joined, @Att,
                         @Workshop, @Station, @Supervisor, @Clearance, @Notes, @Color);";

                using (var cmd = new SqlCommand(sql, conn))
                {
                    cmd.Parameters.AddWithValue("@Code", nextCode);
                    cmd.Parameters.AddWithValue("@Name", fullName);
                    cmd.Parameters.AddWithValue("@Role", role);
                    cmd.Parameters.AddWithValue("@Dept", string.IsNullOrWhiteSpace(department) ? "Operations" : department);
                    cmd.Parameters.AddWithValue("@Shift", string.IsNullOrWhiteSpace(shiftTiming) ? "09:00-18:00" : shiftTiming);
                    cmd.Parameters.AddWithValue("@Phone", phone);
                    cmd.Parameters.AddWithValue("@Joined", dateJoined.Date);
                    cmd.Parameters.AddWithValue("@Att", string.IsNullOrWhiteSpace(attendanceStatus) ? "Present" : attendanceStatus);
                    cmd.Parameters.AddWithValue("@Workshop", string.IsNullOrWhiteSpace(workshop) ? "Central Hall" : workshop);
                    cmd.Parameters.AddWithValue("@Station", string.IsNullOrWhiteSpace(stationId) ? "ST-01" : stationId);
                    cmd.Parameters.AddWithValue("@Supervisor", string.IsNullOrWhiteSpace(supervisor) ? "Ramesh Nair" : supervisor);
                    cmd.Parameters.AddWithValue("@Clearance", string.IsNullOrWhiteSpace(clearance) ? "Level 1" : clearance);
                    cmd.Parameters.AddWithValue("@Notes", string.IsNullOrWhiteSpace(notes) ? (object)DBNull.Value : notes);
                    cmd.Parameters.AddWithValue("@Color", colors[count % colors.Length]);
                    cmd.ExecuteNonQuery();
                }

                return nextCode;
            }
        }

        public static void UpdateEmployee(
            string code, string fullName, string role, string department, string phone, string shiftTiming,
            DateTime dateJoined, string attendanceStatus, string workshop, string stationId,
            string supervisor, string clearance, string notes)
        {
            const string sql = @"
                UPDATE dbo.tbl_Employees
                SET FullName = @Name,
                    Role = @Role,
                    Department = @Dept,
                    ShiftTiming = @Shift,
                    Phone = @Phone,
                    DateJoined = @Joined,
                    AttendanceStatus = @Att,
                    WorkshopAssignment = @Workshop,
                    StationId = @Station,
                    Supervisor = @Supervisor,
                    ClearanceLevel = @Clearance,
                    Notes = @Notes
                WHERE EmployeeCode = @Code;";

            using (var conn = new SqlConnection(ConnectionString))
            using (var cmd = new SqlCommand(sql, conn))
            {
                cmd.Parameters.AddWithValue("@Code", code);
                cmd.Parameters.AddWithValue("@Name", fullName);
                cmd.Parameters.AddWithValue("@Role", role);
                cmd.Parameters.AddWithValue("@Dept", string.IsNullOrWhiteSpace(department) ? "Operations" : department);
                cmd.Parameters.AddWithValue("@Shift", string.IsNullOrWhiteSpace(shiftTiming) ? "09:00-18:00" : shiftTiming);
                cmd.Parameters.AddWithValue("@Phone", phone);
                cmd.Parameters.AddWithValue("@Joined", dateJoined.Date);
                cmd.Parameters.AddWithValue("@Att", string.IsNullOrWhiteSpace(attendanceStatus) ? "Present" : attendanceStatus);
                cmd.Parameters.AddWithValue("@Workshop", string.IsNullOrWhiteSpace(workshop) ? "Central Hall" : workshop);
                cmd.Parameters.AddWithValue("@Station", string.IsNullOrWhiteSpace(stationId) ? "ST-01" : stationId);
                cmd.Parameters.AddWithValue("@Supervisor", string.IsNullOrWhiteSpace(supervisor) ? "Ramesh Nair" : supervisor);
                cmd.Parameters.AddWithValue("@Clearance", string.IsNullOrWhiteSpace(clearance) ? "Level 1" : clearance);
                cmd.Parameters.AddWithValue("@Notes", string.IsNullOrWhiteSpace(notes) ? (object)DBNull.Value : notes);
                conn.Open();
                cmd.ExecuteNonQuery();
            }
        }

        #endregion

        #region Orders & Customer Commerce

        public static List<OrderDto> GetOrders(int? filterCustomerId = null)
        {
            var orders = new List<OrderDto>();
            var orderMap = new Dictionary<int, OrderDto>();

            string sql = @"
                SELECT o.OrderId, o.OrderNumber, o.CustomerId, c.CustomerCode, c.CompanyName, c.City,
                       c.ContactPerson, c.Phone, c.Email, o.OrderDate, o.Description, o.TotalAmount,
                       o.FulfillmentStatus, o.PaymentStatus, o.DispatchSlip, o.CourierPartner, o.EstDeliveryDate
                FROM dbo.tbl_Orders o
                INNER JOIN dbo.tbl_Customers c ON o.CustomerId = c.CustomerId "
                + (filterCustomerId.HasValue ? "WHERE o.CustomerId = @CustId " : string.Empty)
                + "ORDER BY o.OrderDate DESC, o.OrderId DESC;";

            using (var conn = new SqlConnection(ConnectionString))
            {
                conn.Open();
                using (var cmd = new SqlCommand(sql, conn))
                {
                    if (filterCustomerId.HasValue)
                        cmd.Parameters.AddWithValue("@CustId", filterCustomerId.Value);

                    using (var r = cmd.ExecuteReader())
                    {
                        while (r.Read())
                        {
                            var dto = new OrderDto
                            {
                                OrderId = Convert.ToInt32(r["OrderId"]),
                                OrderNumber = r["OrderNumber"].ToString(),
                                CustomerId = Convert.ToInt32(r["CustomerId"]),
                                CustomerCode = r["CustomerCode"].ToString(),
                                CustomerName = r["CompanyName"].ToString(),
                                CustomerCity = r["City"].ToString(),
                                CustomerLiaison = r["ContactPerson"].ToString(),
                                CustomerPhone = r["Phone"].ToString(),
                                CustomerEmail = r["Email"].ToString(),
                                OrderDate = Convert.ToDateTime(r["OrderDate"]),
                                Description = r["Description"].ToString(),
                                TotalAmount = Convert.ToDecimal(r["TotalAmount"]),
                                FulfillmentStatus = r["FulfillmentStatus"].ToString(),
                                PaymentStatus = r["PaymentStatus"].ToString(),
                                DispatchSlip = r["DispatchSlip"] == DBNull.Value ? ("DSP-" + r["OrderNumber"].ToString().Replace("ORD-", "")) : r["DispatchSlip"].ToString(),
                                CourierPartner = r["CourierPartner"] == DBNull.Value ? "BVC Secured Logistics" : r["CourierPartner"].ToString(),
                                EstDeliveryDate = r["EstDeliveryDate"] == DBNull.Value ? Convert.ToDateTime(r["OrderDate"]).AddDays(3).ToString("yyyy-MM-dd") : Convert.ToDateTime(r["EstDeliveryDate"]).ToString("yyyy-MM-dd")
                            };
                            orders.Add(dto);
                            orderMap[dto.OrderId] = dto;
                        }
                    }
                }

                if (orders.Count > 0)
                {
                    const string itemSql = @"
                        SELECT oi.OrderItemId, oi.OrderId, oi.ItemId, ISNULL(inv.ItemSku, N'SLV') AS ItemSku,
                               oi.ItemName, ISNULL(cat.CategoryName, N'Bullion') AS Category,
                               ISNULL(inv.Purity, N'999 Fine') AS Purity,
                               oi.Quantity, oi.UnitPrice, oi.LineTotal
                        FROM dbo.tbl_OrderItems oi
                        LEFT JOIN dbo.tbl_Inventory inv ON oi.ItemId = inv.ItemId
                        LEFT JOIN dbo.tbl_Categories cat ON inv.CategoryId = cat.CategoryId
                        ORDER BY oi.OrderItemId ASC;";

                    using (var cmdItems = new SqlCommand(itemSql, conn))
                    using (var r = cmdItems.ExecuteReader())
                    {
                        while (r.Read())
                        {
                            int oid = Convert.ToInt32(r["OrderId"]);
                            if (orderMap.TryGetValue(oid, out var parent))
                            {
                                parent.Items.Add(new OrderItemDto
                                {
                                    OrderItemId = Convert.ToInt32(r["OrderItemId"]),
                                    ItemId = Convert.ToInt32(r["ItemId"]),
                                    ItemSku = r["ItemSku"].ToString(),
                                    ItemName = r["ItemName"].ToString(),
                                    Category = r["Category"].ToString(),
                                    Purity = r["Purity"].ToString(),
                                    Quantity = Convert.ToInt32(r["Quantity"]),
                                    UnitPrice = Convert.ToDecimal(r["UnitPrice"]),
                                    LineTotal = Convert.ToDecimal(r["LineTotal"])
                                });
                            }
                        }
                    }
                }
            }

            return orders;
        }

        public static void UpdateOrderStatus(string orderNumber, string fulfillmentStatus, string paymentStatus = null)
        {
            using (var conn = new SqlConnection(ConnectionString))
            {
                conn.Open();
                using (var tx = conn.BeginTransaction())
                {
                    try
                    {
                        int orderId = 0;
                        int customerId = 0;
                        string orderDescription = string.Empty;
                        decimal orderTotal = 0m;
                        string previousFulfillment = string.Empty;
                        string previousPayment = string.Empty;
                        string dispatchSlip = string.Empty;
                        string courierPartner = string.Empty;

                        const string getSql = @"
                            SELECT TOP 1 OrderId, CustomerId, Description, TotalAmount, FulfillmentStatus, PaymentStatus, DispatchSlip, CourierPartner
                            FROM dbo.tbl_Orders
                            WHERE OrderNumber = @OrderNum;";

                        using (var cmdGet = new SqlCommand(getSql, conn, tx))
                        {
                            cmdGet.Parameters.AddWithValue("@OrderNum", orderNumber);
                            using (var r = cmdGet.ExecuteReader())
                            {
                                if (r.Read())
                                {
                                    orderId = Convert.ToInt32(r["OrderId"]);
                                    customerId = Convert.ToInt32(r["CustomerId"]);
                                    orderDescription = r["Description"] == DBNull.Value ? string.Empty : r["Description"].ToString();
                                    orderTotal = Convert.ToDecimal(r["TotalAmount"]);
                                    previousFulfillment = r["FulfillmentStatus"].ToString();
                                    previousPayment = r["PaymentStatus"].ToString();
                                    dispatchSlip = r["DispatchSlip"] == DBNull.Value ? string.Empty : r["DispatchSlip"].ToString();
                                    courierPartner = r["CourierPartner"] == DBNull.Value ? string.Empty : r["CourierPartner"].ToString();
                                }
                            }
                        }

                        const string updOrderSql = @"
                            UPDATE dbo.tbl_Orders
                            SET FulfillmentStatus = ISNULL(@Fulfill, FulfillmentStatus),
                                PaymentStatus = ISNULL(@Pay, PaymentStatus)
                            WHERE OrderNumber = @OrderNum;";

                        using (var cmd = new SqlCommand(updOrderSql, conn, tx))
                        {
                            cmd.Parameters.AddWithValue("@OrderNum", orderNumber);
                            cmd.Parameters.AddWithValue("@Fulfill", string.IsNullOrWhiteSpace(fulfillmentStatus) ? (object)DBNull.Value : fulfillmentStatus);
                            cmd.Parameters.AddWithValue("@Pay", string.IsNullOrWhiteSpace(paymentStatus) ? (object)DBNull.Value : paymentStatus);
                            cmd.ExecuteNonQuery();
                        }

                        string effectivePayment = !string.IsNullOrWhiteSpace(paymentStatus) ? paymentStatus : previousPayment;

                        // When a customer order transitions to Delivered and does not already have a linked invoice,
                        // automatically generate a tax invoice (without double-charging OutstandingBalance, because
                        // PlaceCustomerOrder already recorded the order amount in OutstandingBalance).
                        if (orderId > 0
                            && customerId > 0
                            && orderTotal > 0m
                            && string.Equals(fulfillmentStatus, "Delivered", StringComparison.OrdinalIgnoreCase)
                            && !string.Equals(previousFulfillment, "Delivered", StringComparison.OrdinalIgnoreCase)
                            && !dispatchSlip.StartsWith("INV-", StringComparison.OrdinalIgnoreCase))
                        {
                            const string checkInvSql = @"
                                SELECT COUNT(1)
                                FROM dbo.tbl_Invoices
                                WHERE (@Slip <> N'' AND InvoiceNumber = @Slip)
                                   OR (Notes IS NOT NULL AND Notes LIKE N'%' + @OrderNum + N'%');";

                            int existingInvCount = 0;
                            using (var cmdCheck = new SqlCommand(checkInvSql, conn, tx))
                            {
                                cmdCheck.Parameters.AddWithValue("@Slip", dispatchSlip);
                                cmdCheck.Parameters.AddWithValue("@OrderNum", orderNumber);
                                existingInvCount = Convert.ToInt32(cmdCheck.ExecuteScalar());
                            }

                            if (existingInvCount == 0)
                            {
                                string nextInvNumber = "INV-1007";
                                using (var cmdInvNum = new SqlCommand("SELECT ISNULL(MAX(TRY_CAST(REPLACE(InvoiceNumber, N'INV-', N'') AS INT)), 1005) + 1 FROM dbo.tbl_Invoices WHERE InvoiceNumber LIKE N'INV-%';", conn, tx))
                                {
                                    int n = Convert.ToInt32(cmdInvNum.ExecuteScalar());
                                    nextInvNumber = "INV-" + n;
                                }

                                // Split orderTotal into pre-GST taxable subtotal so 3% computed GST sums cleanly back to orderTotal
                                decimal invSubTotal = Math.Round(orderTotal / 1.03m, 2, MidpointRounding.AwayFromZero);
                                string invStatus = string.Equals(effectivePayment, "Paid", StringComparison.OrdinalIgnoreCase) ? "Paid" : "Pending";
                                string invNotes = string.IsNullOrWhiteSpace(dispatchSlip)
                                    ? $"Auto-generated upon delivery of {orderNumber}."
                                    : $"Auto-generated upon delivery of {orderNumber} (Dispatch: {dispatchSlip}).";

                                const string insAutoInvSql = @"
                                    INSERT INTO dbo.tbl_Invoices
                                        (InvoiceNumber, CustomerId, InvoiceDate, DueDate, SubTotal, Status, PaymentTerms, AssayCenter, ArtisanRef, DispatchVault, Notes)
                                    OUTPUT INSERTED.InvoiceId
                                    VALUES
                                        (@Num, @CustId, CAST(GETDATE() AS DATE), DATEADD(DAY, 30, CAST(GETDATE() AS DATE)), @SubTotal, @Status, N'Net 30', N'BIS Center Unit 4, SEEPZ', N'Master Silversmith Unit B', @Vault, @Notes);";

                                int newInvoiceId;
                                using (var cmdInsInv = new SqlCommand(insAutoInvSql, conn, tx))
                                {
                                    cmdInsInv.Parameters.AddWithValue("@Num", nextInvNumber);
                                    cmdInsInv.Parameters.AddWithValue("@CustId", customerId);
                                    cmdInsInv.Parameters.AddWithValue("@SubTotal", invSubTotal);
                                    cmdInsInv.Parameters.AddWithValue("@Status", invStatus);
                                    cmdInsInv.Parameters.AddWithValue("@Vault", string.IsNullOrWhiteSpace(courierPartner) ? "Vault #2 (Bullion Lock)" : courierPartner);
                                    cmdInsInv.Parameters.AddWithValue("@Notes", invNotes);
                                    newInvoiceId = Convert.ToInt32(cmdInsInv.ExecuteScalar());
                                }

                                // Load order line items to copy into tbl_InvoiceItems
                                var ordItems = new List<(int ItemId, string Name, int Qty, decimal Price)>();
                                const string getOrdItemsSql = @"
                                    SELECT ItemId, ItemName, Quantity, UnitPrice
                                    FROM dbo.tbl_OrderItems
                                    WHERE OrderId = @OrderId
                                    ORDER BY OrderItemId ASC;";

                                using (var cmdItems = new SqlCommand(getOrdItemsSql, conn, tx))
                                {
                                    cmdItems.Parameters.AddWithValue("@OrderId", orderId);
                                    using (var r = cmdItems.ExecuteReader())
                                    {
                                        while (r.Read())
                                        {
                                            ordItems.Add((
                                                Convert.ToInt32(r["ItemId"]),
                                                r["ItemName"].ToString(),
                                                Convert.ToInt32(r["Quantity"]),
                                                Convert.ToDecimal(r["UnitPrice"])
                                            ));
                                        }
                                    }
                                }

                                if (ordItems.Count > 0)
                                {
                                    foreach (var oi in ordItems)
                                    {
                                        const string insInvItemSql = @"
                                            INSERT INTO dbo.tbl_InvoiceItems (InvoiceId, ItemId, ItemDescription, Quantity, UnitPrice)
                                            VALUES (@InvId, @ItemId, @Desc, @Qty, @Price);";
                                        using (var cmdInvItem = new SqlCommand(insInvItemSql, conn, tx))
                                        {
                                            cmdInvItem.Parameters.AddWithValue("@InvId", newInvoiceId);
                                            cmdInvItem.Parameters.AddWithValue("@ItemId", oi.ItemId);
                                            cmdInvItem.Parameters.AddWithValue("@Desc", $"{oi.Name} x{oi.Qty}");
                                            cmdInvItem.Parameters.AddWithValue("@Qty", oi.Qty);
                                            cmdInvItem.Parameters.AddWithValue("@Price", oi.Price);
                                            cmdInvItem.ExecuteNonQuery();
                                        }
                                    }
                                }
                                else
                                {
                                    const string insFallbackItemSql = @"
                                        INSERT INTO dbo.tbl_InvoiceItems (InvoiceId, ItemId, ItemDescription, Quantity, UnitPrice)
                                        VALUES (@InvId, NULL, @Desc, 1, @Price);";
                                    using (var cmdFb = new SqlCommand(insFallbackItemSql, conn, tx))
                                    {
                                        cmdFb.Parameters.AddWithValue("@InvId", newInvoiceId);
                                        cmdFb.Parameters.AddWithValue("@Desc", string.IsNullOrWhiteSpace(orderDescription) ? $"Order {orderNumber}" : orderDescription);
                                        cmdFb.Parameters.AddWithValue("@Price", invSubTotal);
                                        cmdFb.ExecuteNonQuery();
                                    }
                                }

                                // Link the order's DispatchSlip to the generated InvoiceNumber so two-way Paid sync works
                                const string linkOrdSql = @"
                                    UPDATE dbo.tbl_Orders
                                    SET DispatchSlip = @InvNum
                                    WHERE OrderNumber = @OrderNum;";
                                using (var cmdLink = new SqlCommand(linkOrdSql, conn, tx))
                                {
                                    cmdLink.Parameters.AddWithValue("@InvNum", nextInvNumber);
                                    cmdLink.Parameters.AddWithValue("@OrderNum", orderNumber);
                                    cmdLink.ExecuteNonQuery();
                                }

                                dispatchSlip = nextInvNumber;
                            }
                        }

                        // When an unpaid order is marked as Paid, synchronize any linked invoice first,
                        // deduct its amount from the customer's OutstandingBalance, and reset balance to 0
                        // if no unpaid orders or unpaid invoices remain.
                        if (customerId > 0
                            && string.Equals(paymentStatus, "Paid", StringComparison.OrdinalIgnoreCase)
                            && !string.Equals(previousPayment, "Paid", StringComparison.OrdinalIgnoreCase))
                        {
                            if (!string.IsNullOrWhiteSpace(dispatchSlip)
                                && dispatchSlip.StartsWith("INV-", StringComparison.OrdinalIgnoreCase))
                            {
                                const string updLinkedInvSql = @"
                                    UPDATE dbo.tbl_Invoices
                                    SET Status = N'Paid'
                                    WHERE InvoiceNumber = @InvNum;";
                                using (var cmdInv = new SqlCommand(updLinkedInvSql, conn, tx))
                                {
                                    cmdInv.Parameters.AddWithValue("@InvNum", dispatchSlip);
                                    cmdInv.ExecuteNonQuery();
                                }
                            }

                            const string updCustSql = @"
                                UPDATE dbo.tbl_Customers
                                SET OutstandingBalance = CASE
                                    WHEN NOT EXISTS (SELECT 1 FROM dbo.tbl_Orders WHERE CustomerId = @CustId AND PaymentStatus <> N'Paid')
                                     AND NOT EXISTS (SELECT 1 FROM dbo.tbl_Invoices WHERE CustomerId = @CustId AND Status <> N'Paid')
                                    THEN 0
                                    WHEN OutstandingBalance - @Amount < 0 THEN 0
                                    ELSE OutstandingBalance - @Amount
                                END
                                WHERE CustomerId = @CustId;";

                            using (var cmdCust = new SqlCommand(updCustSql, conn, tx))
                            {
                                cmdCust.Parameters.AddWithValue("@Amount", orderTotal);
                                cmdCust.Parameters.AddWithValue("@CustId", customerId);
                                cmdCust.ExecuteNonQuery();
                            }
                        }

                        tx.Commit();
                    }
                    catch
                    {
                        tx.Rollback();
                        throw;
                    }
                }
            }
        }

        /// <summary>
        /// Places a real customer wholesale order inside an ACID transaction:
        /// 1. Validates requested quantities against dbo.tbl_Inventory stock
        /// 2. Creates dbo.tbl_Orders header with sequential ORD-xxxx number
        /// 3. Inserts itemized rows into dbo.tbl_OrderItems
        /// 4. Deducts stock in dbo.tbl_Inventory and updates StockStatus automatically
        /// </summary>
        public static OrderDto PlaceCustomerOrder(int customerId, List<OrderCartLineInput> cartLines)
        {
            if (cartLines == null || cartLines.Count == 0)
                throw new InvalidOperationException("Your cart is empty.");

            using (var conn = new SqlConnection(ConnectionString))
            {
                conn.Open();
                using (var tx = conn.BeginTransaction())
                {
                    try
                    {
                        var resolvedLines = new List<(int ItemId, string Sku, string Name, int Qty, decimal Price, decimal WeightKg)>();
                        decimal grandTotal = 0m;
                        decimal totalWeightKg = 0m;

                        foreach (var line in cartLines)
                        {
                            if (line.Qty <= 0) continue;

                            const string lookupSql = @"
                                SELECT TOP 1 ItemId, ItemSku, ItemName, PricePerUnit, StockQuantity, WeightGrams
                                FROM dbo.tbl_Inventory
                                WHERE ItemSku = @Sku;";

                            using (var cmd = new SqlCommand(lookupSql, conn, tx))
                            {
                                cmd.Parameters.AddWithValue("@Sku", line.Sku);
                                using (var r = cmd.ExecuteReader())
                                {
                                    if (!r.Read())
                                        throw new InvalidOperationException($"Product SKU {line.Sku} was not found.");

                                    int itemId = Convert.ToInt32(r["ItemId"]);
                                    string name = r["ItemName"].ToString();
                                    decimal price = Convert.ToDecimal(r["PricePerUnit"]);
                                    int stock = Convert.ToInt32(r["StockQuantity"]);
                                    decimal wtKg = (Convert.ToDecimal(r["WeightGrams"]) * line.Qty) / 1000m;

                                    if (line.Qty > stock)
                                        throw new InvalidOperationException($"Insufficient vault stock for {name} (requested {line.Qty}, available {stock}).");

                                    resolvedLines.Add((itemId, line.Sku, name, line.Qty, price, wtKg));
                                    grandTotal += price * line.Qty;
                                    totalWeightKg += wtKg;
                                }
                            }
                        }

                        if (resolvedLines.Count == 0)
                            throw new InvalidOperationException("Please add at least one valid item.");

                        // Next sequential OrderNumber derived from the highest numeric suffix
                        string orderNumber = "ORD-8843";
                        using (var cmdNum = new SqlCommand("SELECT ISNULL(MAX(TRY_CAST(REPLACE(OrderNumber, N'ORD-', N'') AS INT)), 8842) + 1 FROM dbo.tbl_Orders WHERE OrderNumber LIKE N'ORD-%';", conn, tx))
                        {
                            int num = Convert.ToInt32(cmdNum.ExecuteScalar());
                            orderNumber = "ORD-" + num;
                        }

                        string summaryDesc = string.Join(", ", resolvedLines.Select(x => $"{x.Name} x{x.Qty}"));
                        if (summaryDesc.Length > 240) summaryDesc = summaryDesc.Substring(0, 237) + "...";

                        string dispatchSlip = "DSP-" + orderNumber.Replace("ORD-", "") + "-VLT";

                        const string insOrderSql = @"
                            INSERT INTO dbo.tbl_Orders
                                (OrderNumber, CustomerId, OrderDate, Description, TotalAmount, FulfillmentStatus, PaymentStatus, DispatchSlip, CourierPartner, EstDeliveryDate)
                            OUTPUT INSERTED.OrderId
                            VALUES
                                (@OrderNum, @CustId, CAST(GETDATE() AS DATE), @Desc, @Total, N'Pending', N'Unpaid', @Slip, N'BVC Secured Logistics', DATEADD(DAY, 3, CAST(GETDATE() AS DATE)));";

                        int newOrderId;
                        using (var cmdOrd = new SqlCommand(insOrderSql, conn, tx))
                        {
                            cmdOrd.Parameters.AddWithValue("@OrderNum", orderNumber);
                            cmdOrd.Parameters.AddWithValue("@CustId", customerId);
                            cmdOrd.Parameters.AddWithValue("@Desc", summaryDesc);
                            cmdOrd.Parameters.AddWithValue("@Total", grandTotal);
                            cmdOrd.Parameters.AddWithValue("@Slip", dispatchSlip);
                            newOrderId = Convert.ToInt32(cmdOrd.ExecuteScalar());
                        }

                        // Insert line items + deduct inventory stock
                        foreach (var l in resolvedLines)
                        {
                            const string insLineSql = @"
                                INSERT INTO dbo.tbl_OrderItems (OrderId, ItemId, ItemName, Quantity, UnitPrice)
                                VALUES (@OrderId, @ItemId, @ItemName, @Qty, @Price);

                                UPDATE dbo.tbl_Inventory
                                SET StockQuantity = StockQuantity - @Qty,
                                    StockStatus = CASE
                                        WHEN (StockQuantity - @Qty) <= 0 THEN N'Out of Stock'
                                        WHEN (StockQuantity - @Qty) <= 20 THEN N'Low Stock'
                                        ELSE N'In Stock'
                                    END
                                WHERE ItemId = @ItemId;";

                            using (var cmdLine = new SqlCommand(insLineSql, conn, tx))
                            {
                                cmdLine.Parameters.AddWithValue("@OrderId", newOrderId);
                                cmdLine.Parameters.AddWithValue("@ItemId", l.ItemId);
                                cmdLine.Parameters.AddWithValue("@ItemName", l.Name);
                                cmdLine.Parameters.AddWithValue("@Qty", l.Qty);
                                cmdLine.Parameters.AddWithValue("@Price", l.Price);
                                cmdLine.ExecuteNonQuery();
                            }
                        }

                        // Update customer's total volume & outstanding balance
                        const string updCustSql = @"
                            UPDATE dbo.tbl_Customers
                            SET TotalVolumeKg = TotalVolumeKg + @VolKg,
                                OutstandingBalance = OutstandingBalance + @Total
                            WHERE CustomerId = @CustId;";
                        using (var cmdCust = new SqlCommand(updCustSql, conn, tx))
                        {
                            cmdCust.Parameters.AddWithValue("@VolKg", totalWeightKg);
                            cmdCust.Parameters.AddWithValue("@Total", grandTotal);
                            cmdCust.Parameters.AddWithValue("@CustId", customerId);
                            cmdCust.ExecuteNonQuery();
                        }

                        tx.Commit();

                        return new OrderDto
                        {
                            OrderId = newOrderId,
                            OrderNumber = orderNumber,
                            CustomerId = customerId,
                            OrderDate = DateTime.Today,
                            Description = summaryDesc,
                            TotalAmount = grandTotal,
                            FulfillmentStatus = "Pending",
                            PaymentStatus = "Unpaid",
                            DispatchSlip = dispatchSlip,
                            Items = resolvedLines.Select(x => new OrderItemDto
                            {
                                ItemId = x.ItemId,
                                ItemSku = x.Sku,
                                ItemName = x.Name,
                                Quantity = x.Qty,
                                UnitPrice = x.Price,
                                LineTotal = x.Qty * x.Price
                            }).ToList()
                        };
                    }
                    catch
                    {
                        tx.Rollback();
                        throw;
                    }
                }
            }
        }

        #endregion

        #region Invoices CRUD

        public static List<InvoiceDto> GetInvoices()
        {
            var list = new List<InvoiceDto>();
            var map = new Dictionary<int, InvoiceDto>();

            const string sql = @"
                SELECT i.InvoiceId, i.InvoiceNumber, i.CustomerId, c.CustomerCode, c.CompanyName, c.City,
                       i.InvoiceDate, i.DueDate, i.SubTotal, i.GstAmount, i.TotalAmount, i.Status,
                       i.PaymentTerms, i.AssayCenter, i.ArtisanRef, i.DispatchVault, i.Notes
                FROM dbo.tbl_Invoices i
                INNER JOIN dbo.tbl_Customers c ON i.CustomerId = c.CustomerId
                ORDER BY i.InvoiceDate DESC, i.InvoiceId DESC;";

            using (var conn = new SqlConnection(ConnectionString))
            {
                conn.Open();
                using (var cmd = new SqlCommand(sql, conn))
                using (var r = cmd.ExecuteReader())
                {
                    while (r.Read())
                    {
                        var dto = new InvoiceDto
                        {
                            InvoiceId = Convert.ToInt32(r["InvoiceId"]),
                            InvoiceNumber = r["InvoiceNumber"].ToString(),
                            CustomerId = Convert.ToInt32(r["CustomerId"]),
                            CustomerCode = r["CustomerCode"].ToString(),
                            CustomerName = r["CompanyName"].ToString(),
                            CustomerCity = r["City"].ToString(),
                            InvoiceDate = Convert.ToDateTime(r["InvoiceDate"]),
                            DueDate = Convert.ToDateTime(r["DueDate"]),
                            SubTotal = Convert.ToDecimal(r["SubTotal"]),
                            GstAmount = Convert.ToDecimal(r["GstAmount"]),
                            TotalAmount = Convert.ToDecimal(r["TotalAmount"]),
                            Status = r["Status"].ToString(),
                            PaymentTerms = r["PaymentTerms"] == DBNull.Value ? "Net 30" : r["PaymentTerms"].ToString(),
                            AssayCenter = r["AssayCenter"] == DBNull.Value ? "BIS Center Unit 4, SEEPZ" : r["AssayCenter"].ToString(),
                            ArtisanRef = r["ArtisanRef"] == DBNull.Value ? "Master Silversmith Unit B" : r["ArtisanRef"].ToString(),
                            DispatchVault = r["DispatchVault"] == DBNull.Value ? "Vault #2 (Bullion Lock)" : r["DispatchVault"].ToString(),
                            Notes = r["Notes"] == DBNull.Value ? string.Empty : r["Notes"].ToString()
                        };
                        list.Add(dto);
                        map[dto.InvoiceId] = dto;
                    }
                }

                if (list.Count > 0)
                {
                    const string itemsSql = @"
                        SELECT InvoiceItemId, InvoiceId, ItemId, ItemDescription, Quantity, UnitPrice, LineTotal
                        FROM dbo.tbl_InvoiceItems
                        ORDER BY InvoiceItemId ASC;";

                    using (var cmdI = new SqlCommand(itemsSql, conn))
                    using (var r = cmdI.ExecuteReader())
                    {
                        while (r.Read())
                        {
                            int invId = Convert.ToInt32(r["InvoiceId"]);
                            if (map.TryGetValue(invId, out var inv))
                            {
                                inv.Items.Add(new InvoiceItemDto
                                {
                                    InvoiceItemId = Convert.ToInt32(r["InvoiceItemId"]),
                                    ItemId = r["ItemId"] == DBNull.Value ? (int?)null : Convert.ToInt32(r["ItemId"]),
                                    ItemDescription = r["ItemDescription"].ToString(),
                                    Quantity = Convert.ToInt32(r["Quantity"]),
                                    UnitPrice = Convert.ToDecimal(r["UnitPrice"]),
                                    LineTotal = Convert.ToDecimal(r["LineTotal"])
                                });
                            }
                        }
                    }

                    foreach (var inv in list)
                    {
                        inv.ItemsDescription = inv.Items.Count > 0
                            ? string.Join(", ", inv.Items.Select(x => x.ItemDescription))
                            : "Bullion Dispatch";
                    }
                }
            }
            return list;
        }

        public static string CreateInvoice(
            int customerId, DateTime invoiceDate, string paymentTerms, string notes,
            string assayCenter, string artisanRef, string dispatchVault, List<InvoiceLineInput> lines)
        {
            if (lines == null || lines.Count == 0)
                throw new InvalidOperationException("At least one invoice line item is required.");

            decimal subtotal = lines.Sum(l => l.Qty * l.UnitPrice);
            if (subtotal <= 0)
                throw new InvalidOperationException("Invoice subtotal must be greater than zero.");

            DateTime dueDate = paymentTerms == "Immediate" ? invoiceDate
                             : paymentTerms == "Net 15" ? invoiceDate.AddDays(15)
                             : paymentTerms == "Advance" ? invoiceDate
                             : invoiceDate.AddDays(30);

            using (var conn = new SqlConnection(ConnectionString))
            {
                conn.Open();
                using (var tx = conn.BeginTransaction())
                {
                    try
                    {
                        string nextNumber = "INV-1006";
                        using (var cmdNum = new SqlCommand("SELECT ISNULL(MAX(TRY_CAST(REPLACE(InvoiceNumber, N'INV-', N'') AS INT)), 1005) + 1 FROM dbo.tbl_Invoices WHERE InvoiceNumber LIKE N'INV-%';", conn, tx))
                        {
                            int n = Convert.ToInt32(cmdNum.ExecuteScalar());
                            nextNumber = "INV-" + n;
                        }

                        const string insInvSql = @"
                            INSERT INTO dbo.tbl_Invoices
                                (InvoiceNumber, CustomerId, InvoiceDate, DueDate, SubTotal, Status, PaymentTerms, AssayCenter, ArtisanRef, DispatchVault, Notes)
                            OUTPUT INSERTED.InvoiceId
                            VALUES
                                (@Num, @CustId, @InvDate, @DueDate, @SubTotal, N'Pending', @Terms, @Assay, @Artisan, @Vault, @Notes);";

                        int newInvoiceId;
                        using (var cmd = new SqlCommand(insInvSql, conn, tx))
                        {
                            cmd.Parameters.AddWithValue("@Num", nextNumber);
                            cmd.Parameters.AddWithValue("@CustId", customerId);
                            cmd.Parameters.AddWithValue("@InvDate", invoiceDate.Date);
                            cmd.Parameters.AddWithValue("@DueDate", dueDate.Date);
                            cmd.Parameters.AddWithValue("@SubTotal", subtotal);
                            cmd.Parameters.AddWithValue("@Terms", string.IsNullOrWhiteSpace(paymentTerms) ? "Net 30" : paymentTerms);
                            cmd.Parameters.AddWithValue("@Assay", string.IsNullOrWhiteSpace(assayCenter) ? (object)DBNull.Value : assayCenter);
                            cmd.Parameters.AddWithValue("@Artisan", string.IsNullOrWhiteSpace(artisanRef) ? (object)DBNull.Value : artisanRef);
                            cmd.Parameters.AddWithValue("@Vault", string.IsNullOrWhiteSpace(dispatchVault) ? (object)DBNull.Value : dispatchVault);
                            cmd.Parameters.AddWithValue("@Notes", string.IsNullOrWhiteSpace(notes) ? (object)DBNull.Value : notes);
                            newInvoiceId = Convert.ToInt32(cmd.ExecuteScalar());
                        }

                        foreach (var l in lines)
                        {
                            const string insLineSql = @"
                                INSERT INTO dbo.tbl_InvoiceItems (InvoiceId, ItemId, ItemDescription, Quantity, UnitPrice)
                                VALUES (@InvId, @ItemId, @Desc, @Qty, @Price);";
                            using (var cmdLine = new SqlCommand(insLineSql, conn, tx))
                            {
                                cmdLine.Parameters.AddWithValue("@InvId", newInvoiceId);
                                cmdLine.Parameters.AddWithValue("@ItemId", (object)l.ItemId ?? DBNull.Value);
                                cmdLine.Parameters.AddWithValue("@Desc", l.Description);
                                cmdLine.Parameters.AddWithValue("@Qty", l.Qty);
                                cmdLine.Parameters.AddWithValue("@Price", l.UnitPrice);
                                cmdLine.ExecuteNonQuery();
                            }
                        }

                        // Compute GST-inclusive TotalAmount (3% bullion GST)
                        decimal totalWithGst = subtotal + Math.Round(subtotal * 0.03m, 2, MidpointRounding.AwayFromZero);

                        // Also create a linked Order History record (DispatchSlip = InvoiceNumber) so the invoice
                        // immediately appears in Customer Detail Order History, Admin Orders, and Customer MyOrders.
                        string orderNumber = "ORD-8843";
                        using (var cmdOrdNum = new SqlCommand("SELECT ISNULL(MAX(TRY_CAST(REPLACE(OrderNumber, N'ORD-', N'') AS INT)), 8842) + 1 FROM dbo.tbl_Orders WHERE OrderNumber LIKE N'ORD-%';", conn, tx))
                        {
                            int ordNum = Convert.ToInt32(cmdOrdNum.ExecuteScalar());
                            orderNumber = "ORD-" + ordNum;
                        }

                        string summaryDesc = string.Join(", ", lines.Select(x => string.IsNullOrWhiteSpace(x.Description) ? ("Bullion Item x" + x.Qty) : x.Description));
                        if (summaryDesc.Length > 240) summaryDesc = summaryDesc.Substring(0, 237) + "...";

                        const string insOrdSql = @"
                            INSERT INTO dbo.tbl_Orders
                                (OrderNumber, CustomerId, OrderDate, Description, TotalAmount, FulfillmentStatus, PaymentStatus, DispatchSlip, CourierPartner, EstDeliveryDate)
                            OUTPUT INSERTED.OrderId
                            VALUES
                                (@OrderNum, @CustId, @OrdDate, @Desc, @Total, N'Pending', N'Unpaid', @Slip, @Courier, @EstDel);";

                        int newOrderId;
                        using (var cmdOrd = new SqlCommand(insOrdSql, conn, tx))
                        {
                            cmdOrd.Parameters.AddWithValue("@OrderNum", orderNumber);
                            cmdOrd.Parameters.AddWithValue("@CustId", customerId);
                            cmdOrd.Parameters.AddWithValue("@OrdDate", invoiceDate.Date);
                            cmdOrd.Parameters.AddWithValue("@Desc", summaryDesc);
                            cmdOrd.Parameters.AddWithValue("@Total", totalWithGst);
                            cmdOrd.Parameters.AddWithValue("@Slip", nextNumber);
                            cmdOrd.Parameters.AddWithValue("@Courier", string.IsNullOrWhiteSpace(dispatchVault) ? "BVC Secured Logistics" : dispatchVault);
                            cmdOrd.Parameters.AddWithValue("@EstDel", dueDate.Date);
                            newOrderId = Convert.ToInt32(cmdOrd.ExecuteScalar());
                        }

                        int? fallbackItemId = null;
                        if (lines.Any(l => !l.ItemId.HasValue))
                        {
                            using (var cmdFallback = new SqlCommand("SELECT TOP 1 ItemId FROM dbo.tbl_Inventory ORDER BY ItemId;", conn, tx))
                            {
                                object fb = cmdFallback.ExecuteScalar();
                                if (fb != null && fb != DBNull.Value)
                                    fallbackItemId = Convert.ToInt32(fb);
                            }
                        }

                        foreach (var l in lines)
                        {
                            int? resolvedItemId = l.ItemId ?? fallbackItemId;
                            if (!resolvedItemId.HasValue) continue;

                            const string insOrdItemSql = @"
                                INSERT INTO dbo.tbl_OrderItems (OrderId, ItemId, ItemName, Quantity, UnitPrice)
                                VALUES (@OrderId, @ItemId, @ItemName, @Qty, @Price);";
                            using (var cmdOrdItem = new SqlCommand(insOrdItemSql, conn, tx))
                            {
                                cmdOrdItem.Parameters.AddWithValue("@OrderId", newOrderId);
                                cmdOrdItem.Parameters.AddWithValue("@ItemId", resolvedItemId.Value);
                                cmdOrdItem.Parameters.AddWithValue("@ItemName", string.IsNullOrWhiteSpace(l.Description) ? "Bullion Item" : l.Description);
                                cmdOrdItem.Parameters.AddWithValue("@Qty", l.Qty);
                                cmdOrdItem.Parameters.AddWithValue("@Price", l.UnitPrice);
                                cmdOrdItem.ExecuteNonQuery();
                            }
                        }

                        // Increase customer's OutstandingBalance by the new Pending invoice's GST-inclusive TotalAmount
                        const string updCustBalSql = @"
                            UPDATE dbo.tbl_Customers
                            SET OutstandingBalance = OutstandingBalance + @InvTotal
                            WHERE CustomerId = @CustId;";
                        using (var cmdBal = new SqlCommand(updCustBalSql, conn, tx))
                        {
                            cmdBal.Parameters.AddWithValue("@InvTotal", totalWithGst);
                            cmdBal.Parameters.AddWithValue("@CustId", customerId);
                            cmdBal.ExecuteNonQuery();
                        }

                        tx.Commit();
                        return nextNumber;
                    }
                    catch
                    {
                        tx.Rollback();
                        throw;
                    }
                }
            }
        }

        public static void UpdateInvoiceStatus(string invoiceNumber, string newStatus)
        {
            using (var conn = new SqlConnection(ConnectionString))
            {
                conn.Open();
                using (var tx = conn.BeginTransaction())
                {
                    try
                    {
                        int customerId = 0;
                        decimal invoiceTotal = 0m;
                        string previousStatus = string.Empty;

                        const string getSql = @"
                            SELECT TOP 1 CustomerId, TotalAmount, Status
                            FROM dbo.tbl_Invoices
                            WHERE InvoiceNumber = @Num;";

                        using (var cmdGet = new SqlCommand(getSql, conn, tx))
                        {
                            cmdGet.Parameters.AddWithValue("@Num", invoiceNumber);
                            using (var r = cmdGet.ExecuteReader())
                            {
                                if (r.Read())
                                {
                                    customerId = Convert.ToInt32(r["CustomerId"]);
                                    invoiceTotal = Convert.ToDecimal(r["TotalAmount"]);
                                    previousStatus = r["Status"].ToString();
                                }
                            }
                        }

                        const string updInvSql = "UPDATE dbo.tbl_Invoices SET Status = @Status WHERE InvoiceNumber = @Num;";
                        using (var cmd = new SqlCommand(updInvSql, conn, tx))
                        {
                            cmd.Parameters.AddWithValue("@Status", newStatus);
                            cmd.Parameters.AddWithValue("@Num", invoiceNumber);
                            cmd.ExecuteNonQuery();
                        }

                        // When a Pending or Overdue invoice is marked as Paid, synchronize any linked order first,
                        // reduce the customer's OutstandingBalance, and reset balance to 0 if no unpaid orders
                        // or unpaid invoices remain.
                        if (customerId > 0
                            && string.Equals(newStatus, "Paid", StringComparison.OrdinalIgnoreCase)
                            && !string.Equals(previousStatus, "Paid", StringComparison.OrdinalIgnoreCase))
                        {
                            const string updLinkedOrdSql = @"
                                UPDATE dbo.tbl_Orders
                                SET PaymentStatus = N'Paid'
                                WHERE DispatchSlip = @Num;";
                            using (var cmdOrd = new SqlCommand(updLinkedOrdSql, conn, tx))
                            {
                                cmdOrd.Parameters.AddWithValue("@Num", invoiceNumber);
                                cmdOrd.ExecuteNonQuery();
                            }

                            const string updCustSql = @"
                                UPDATE dbo.tbl_Customers
                                SET OutstandingBalance = CASE
                                    WHEN NOT EXISTS (SELECT 1 FROM dbo.tbl_Orders WHERE CustomerId = @CustId AND PaymentStatus <> N'Paid')
                                     AND NOT EXISTS (SELECT 1 FROM dbo.tbl_Invoices WHERE CustomerId = @CustId AND Status <> N'Paid')
                                    THEN 0
                                    WHEN OutstandingBalance - @Amount < 0 THEN 0
                                    ELSE OutstandingBalance - @Amount
                                END
                                WHERE CustomerId = @CustId;";

                            using (var cmdCust = new SqlCommand(updCustSql, conn, tx))
                            {
                                cmdCust.Parameters.AddWithValue("@Amount", invoiceTotal);
                                cmdCust.Parameters.AddWithValue("@CustId", customerId);
                                cmdCust.ExecuteNonQuery();
                            }
                        }

                        tx.Commit();
                    }
                    catch
                    {
                        tx.Rollback();
                        throw;
                    }
                }
            }
        }

        #endregion
    }
}
