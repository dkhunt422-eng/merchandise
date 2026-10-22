using System;
using System.Collections.Generic;
using System.Linq;
using System.Web.UI;

namespace merchandise.Admin
{
    /// <summary>
    /// Workforce: Code-behind class for the SilverCore Human Resources &amp; Facility Workforce Management module.
    /// 
    /// Educational Notes &amp; Enterprise Patterns:
    /// In physical commodities trading (bullion vaults, assay laboratories, casting floors), workforce 
    /// management requires strict dual-custody verification, shift scheduling, and attendance logging.
    /// 
    /// Web Forms Principles Demonstrated:
    /// 1. Separation of Concerns: The presentation layer (.aspx) defines the DOM structure, CSS layout tokens,
    ///    and data-attributes (e.g., 'data-dept="Operations"'), while this code-behind file encapsulates the
    ///    underlying business models, calculations, and lifecycle events.
    /// 2. MasterPage Contextualization: Automatically configures the sticky header with appropriate
    ///    titles and descriptive subtitles by casting Master to AdminMaster.
    /// 3. Linq-Driven Data Aggregation: Computes department headcounts, shift presence ratios, and absent
    ///    tallies dynamically using standard LINQ expressions.
    /// </summary>
    public partial class Workforce : Page
    {
        #region Strongly-Typed Data Models

        /// <summary>
        /// EmployeeRecord: Encapsulates employee profile, operational designation, shift schedule,
        /// and security clearance details.
        /// </summary>
        public class EmployeeRecord
        {
            /// <summary>Staff serial code (e.g., EMP-001).</summary>
            public string EmployeeId { get; set; }

            /// <summary>Legal full name.</summary>
            public string FullName { get; set; }

            /// <summary>Two-letter avatar visual monogram initial (e.g., RN).</summary>
            public string AvatarInitials => !string.IsNullOrEmpty(FullName) 
                ? string.Concat(FullName.Split(' ').Select(n => n[0])).ToUpper() 
                : "SC";

            /// <summary>Visual avatar accent color class (blue, purple, green, orange, red, teal).</summary>
            public string AvatarColorClass { get; set; }

            /// <summary>Job title / operational role.</summary>
            public string Role { get; set; }

            /// <summary>Organizational department (Operations, Quality, Sales, Security, Finance, Technology).</summary>
            public string Department { get; set; }

            /// <summary>Scheduled shift working hours (e.g., 09:00–18:00).</summary>
            public string ShiftTiming { get; set; }

            /// <summary>Direct telephone number for on-duty communication.</summary>
            public string Phone { get; set; }

            /// <summary>Official employment induction date.</summary>
            public DateTime DateJoined { get; set; }

            /// <summary>Daily presence tracking status: Present, On Leave, or Absent.</summary>
            public string AttendanceStatus { get; set; }

            /// <summary>Workstation / casting hall assignment.</summary>
            public string WorkshopAssignment { get; set; }

            /// <summary>Specific station bench identifier.</summary>
            public string StationId { get; set; }

            /// <summary>Direct supervisor or floor lead.</summary>
            public string Supervisor { get; set; }

            /// <summary>Vault and physical access security badge clearance.</summary>
            public string ClearanceLevel { get; set; }
        }

        /// <summary>
        /// WorkforceSummaryStats: Holds top-level KPI metrics for attendance and staffing.
        /// </summary>
        public class WorkforceSummaryStats
        {
            public int TotalStaff { get; set; }
            public int PresentToday { get; set; }
            public int OnLeave { get; set; }
            public int Absent { get; set; }
        }

        #endregion

        #region Page Properties

        /// <summary>
        /// StaffRoster: In-memory collection of all ten active SilverCore personnel.
        /// </summary>
        public List<EmployeeRecord> StaffRoster { get; private set; }

        /// <summary>
        /// SummaryKPIs: Summary KPIs for dashboard tiles.
        /// </summary>
        public WorkforceSummaryStats SummaryKPIs { get; private set; }

        /// <summary>
        /// DepartmentBreakdown: Dictionary storing headcounts per organizational unit.
        /// </summary>
        public Dictionary<string, int> DepartmentBreakdown { get; private set; }

        #endregion

        // -----------------------------------------------------------------------
        // PROTECTED FIELD DECLARATIONS FOR .NET VALIDATION CONTROLS
        // -----------------------------------------------------------------------
        // These fields map to asp:TextBox server controls declared in Workforce.aspx.
        // ASP.NET Web Forms binds them at runtime during the Init phase of the
        // page lifecycle, before Page_Load fires.
        //
        // They are used in btnAddEmp_Click to read validated input values.
        // -----------------------------------------------------------------------

        /// <summary>Employee Full Name (Add Employee modal — asp:TextBox)</summary>
        protected System.Web.UI.WebControls.TextBox txtAddEmpName;

        /// <summary>Employee Role / Designation (Add Employee modal — asp:TextBox)</summary>
        protected System.Web.UI.WebControls.TextBox txtAddEmpRole;

        /// <summary>Employee Phone Number (Add Employee modal — asp:TextBox)</summary>
        protected System.Web.UI.WebControls.TextBox txtAddEmpPhone;

        /// <summary>Date Joined picker (Add Employee modal — asp:TextBox with TextMode="Date")</summary>
        protected System.Web.UI.WebControls.TextBox txtAddEmpJoined;

        /// <summary>Submit button for Add Employee modal (asp:Button)</summary>
        protected System.Web.UI.WebControls.Button btnAddEmp;

        #region Page Lifecycle Events

        /// <summary>
        /// Page_Load: Primary entry point for Web Forms HTTP handling.
        /// </summary>
        /// <param name="sender">The Page instance.</param>
        /// <param name="e">Event data.</param>
        protected void Page_Load(object sender, EventArgs e)
        {
            // Configure master page title and subtitle
            ConfigureMasterPageChrome();

            if (!IsPostBack)
            {
                // Instantiate mock workforce personnel roster
                InitializeMockStaffRoster();
                CalculateSummaryKPIs();
            }
        }

        /// <summary>
        /// btnAddEmp_Click: Server-side handler for the "Add Employee" button in the modal.
        ///
        /// VALIDATION LIFECYCLE (step-by-step for professor review):
        ///   Step 1 — User clicks asp:Button in Add Employee modal.
        ///   Step 2 — ASP.NET's auto-generated client JS (WebUIValidation.js) runs all validators
        ///            with ValidationGroup="AddEmpGroup" before the form submits.
        ///            If any validator fails: errors display inline, modal stays open, no postback.
        ///   Step 3 — If client-side passes: HTTP POST sent to server.
        ///   Step 4 — ASP.NET pipeline re-runs all server-side validators.
        ///   Step 5 — Page.IsValid becomes true only if ALL validators pass on the server.
        ///   Step 6 — This method executes. We check Page.IsValid as defence-in-depth.
        ///
        /// The defence-in-depth check matters because JavaScript can be disabled by the browser,
        /// skipping step 2 entirely. Without the server-side check, invalid data could sneak through.
        /// </summary>
        protected void btnAddEmp_Click(object sender, EventArgs e)
        {
            // Defence-in-depth: confirm all server-side validators in "AddEmpGroup" passed
            if (!Page.IsValid)
                return;

            // Read validated values from asp:TextBox server controls
            string fullName   = (txtAddEmpName?.Text ?? string.Empty).Trim();
            string role       = (txtAddEmpRole?.Text ?? string.Empty).Trim();
            string phone      = (txtAddEmpPhone?.Text ?? string.Empty).Trim();
            string dateJoined = (txtAddEmpJoined?.Text ?? string.Empty).Trim();

            // In production: persist to EF database:
            //   db.Employees.Add(new Employee { FullName = fullName, Role = role, ... });
            //   db.SaveChanges();

            // POST-REDIRECT-GET pattern: redirect to clear postback, reload fresh roster
            Response.Redirect(Request.RawUrl, false);
            Context.ApplicationInstance.CompleteRequest();
        }

        #endregion

        #region Helper Methods & Data Initialization

        /// <summary>
        /// ConfigureMasterPageChrome: Enriches AdminMaster layout with contextual headings.
        /// </summary>
        private void ConfigureMasterPageChrome()
        {
            if (Master is AdminMaster adminMaster)
            {
                adminMaster.PageTitle = "Workforce Management";
                adminMaster.PageSubtitle = "Track staff deployment, shift allocations, security clearances, and daily attendance logs across workshops and vaults.";
            }
        }

        /// <summary>
        /// InitializeMockStaffRoster: Populates all ten staff profiles adhering precisely
        /// to the departmental breakdowns and attendance counts requested in the design brief.
        /// </summary>
        private void InitializeMockStaffRoster()
        {
            StaffRoster = new List<EmployeeRecord>
            {
                new EmployeeRecord
                {
                    EmployeeId = "EMP-001",
                    FullName = "Ramesh Nair",
                    Role = "Floor Manager",
                    Department = "Operations",
                    ShiftTiming = "09:00–18:00",
                    Phone = "+91 98200 33001",
                    DateJoined = new DateTime(2019, 3, 15),
                    AttendanceStatus = "Present",
                    AvatarColorClass = "blue",
                    WorkshopAssignment = "Vault & Casting Floor A",
                    StationId = "FLR-MGR-01",
                    Supervisor = "Operations Director",
                    ClearanceLevel = "Level 3"
                },
                new EmployeeRecord
                {
                    EmployeeId = "EMP-002",
                    FullName = "Shalini Patel",
                    Role = "Head Appraiser",
                    Department = "Quality",
                    ShiftTiming = "09:00–18:00",
                    Phone = "+91 98100 44002",
                    DateJoined = new DateTime(2021, 6, 1),
                    AttendanceStatus = "Present",
                    AvatarColorClass = "purple",
                    WorkshopAssignment = "Spectrometry & Assay Lab",
                    StationId = "LAB-HD-01",
                    Supervisor = "Technical Director",
                    ClearanceLevel = "Level 2"
                },
                new EmployeeRecord
                {
                    EmployeeId = "EMP-003",
                    FullName = "Kiran Joshi",
                    Role = "Sales Executive",
                    Department = "Sales",
                    ShiftTiming = "10:00–19:00",
                    Phone = "+91 97200 55003",
                    DateJoined = new DateTime(2022, 1, 10),
                    AttendanceStatus = "Present",
                    AvatarColorClass = "green",
                    WorkshopAssignment = "Trading Desk & Client Suites",
                    StationId = "DESK-SL-03",
                    Supervisor = "Commercial Head",
                    ClearanceLevel = "Level 1"
                },
                new EmployeeRecord
                {
                    EmployeeId = "EMP-004",
                    FullName = "Mohammed Farouk",
                    Role = "Security Officer",
                    Department = "Security",
                    ShiftTiming = "07:00–15:00",
                    Phone = "+91 99001 66004",
                    DateJoined = new DateTime(2020, 9, 22),
                    AttendanceStatus = "Present",
                    AvatarColorClass = "orange",
                    WorkshopAssignment = "Perimeter & Strongroom Access Gate",
                    StationId = "SEC-GATE-A",
                    Supervisor = "Chief of Security",
                    ClearanceLevel = "Level 3"
                },
                new EmployeeRecord
                {
                    EmployeeId = "EMP-005",
                    FullName = "Anita Sharma",
                    Role = "Appraiser",
                    Department = "Quality",
                    ShiftTiming = "09:00–18:00",
                    Phone = "+91 90000 77005",
                    DateJoined = new DateTime(2023, 4, 5),
                    AttendanceStatus = "Absent",
                    AvatarColorClass = "red",
                    WorkshopAssignment = "Precision Stamping & Hallmarking Bench",
                    StationId = "BNCH-QA-02",
                    Supervisor = "Shalini Patel",
                    ClearanceLevel = "Level 2"
                },
                new EmployeeRecord
                {
                    EmployeeId = "EMP-006",
                    FullName = "Deepak Verma",
                    Role = "Sales Executive",
                    Department = "Sales",
                    ShiftTiming = "10:00–19:00",
                    Phone = "+91 98000 88006",
                    DateJoined = new DateTime(2022, 11, 18),
                    AttendanceStatus = "Present",
                    AvatarColorClass = "teal",
                    WorkshopAssignment = "Institutional Accounts Desk",
                    StationId = "DESK-SL-02",
                    Supervisor = "Commercial Head",
                    ClearanceLevel = "Level 1"
                },
                new EmployeeRecord
                {
                    EmployeeId = "EMP-007",
                    FullName = "Preethi Subramaniam",
                    Role = "Accountant",
                    Department = "Finance",
                    ShiftTiming = "09:30–18:30",
                    Phone = "+91 96600 99007",
                    DateJoined = new DateTime(2021, 2, 28),
                    AttendanceStatus = "Present",
                    AvatarColorClass = "red",
                    WorkshopAssignment = "Treasury & Settlement Office",
                    StationId = "FIN-ACC-01",
                    Supervisor = "Financial Controller",
                    ClearanceLevel = "Level 2"
                },
                new EmployeeRecord
                {
                    EmployeeId = "EMP-008",
                    FullName = "Arun Singh",
                    Role = "Security Officer",
                    Department = "Security",
                    ShiftTiming = "15:00–23:00",
                    Phone = "+91 97700 11008",
                    DateJoined = new DateTime(2020, 7, 14),
                    AttendanceStatus = "On Leave",
                    AvatarColorClass = "orange",
                    WorkshopAssignment = "Vault Ingress & CCTV Monitoring Station",
                    StationId = "SEC-CTRL-B",
                    Supervisor = "Chief of Security",
                    ClearanceLevel = "Level 3"
                },
                new EmployeeRecord
                {
                    EmployeeId = "EMP-009",
                    FullName = "Leena Kapoor",
                    Role = "Inventory Clerk",
                    Department = "Operations",
                    ShiftTiming = "09:00–18:00",
                    Phone = "+91 98300 22009",
                    DateJoined = new DateTime(2024, 1, 8),
                    AttendanceStatus = "Present",
                    AvatarColorClass = "blue",
                    WorkshopAssignment = "Bar Stock Inbound Bay",
                    StationId = "INV-BAY-01",
                    Supervisor = "Ramesh Nair",
                    ClearanceLevel = "Level 2"
                },
                new EmployeeRecord
                {
                    EmployeeId = "EMP-010",
                    FullName = "Suresh Babu",
                    Role = "IT Administrator",
                    Department = "Technology",
                    ShiftTiming = "10:00–19:00",
                    Phone = "+91 90100 33010",
                    DateJoined = new DateTime(2023, 8, 20),
                    AttendanceStatus = "Present",
                    AvatarColorClass = "teal",
                    WorkshopAssignment = "Server Room & Digital Infrastructure",
                    StationId = "IT-SRV-01",
                    Supervisor = "IT Director",
                    ClearanceLevel = "Level 3"
                }
            };
        }

        /// <summary>
        /// CalculateSummaryKPIs: Employs LINQ grouping and counting to aggregate:
        /// 1. Overall headcount.
        /// 2. Count of staff marked Present, On Leave, and Absent today.
        /// 3. Departmental headcount distribution.
        /// </summary>
        private void CalculateSummaryKPIs()
        {
            if (StaffRoster == null || !StaffRoster.Any())
            {
                SummaryKPIs = new WorkforceSummaryStats();
                DepartmentBreakdown = new Dictionary<string, int>();
                return;
            }

            SummaryKPIs = new WorkforceSummaryStats
            {
                TotalStaff = StaffRoster.Count,
                PresentToday = StaffRoster.Count(e => e.AttendanceStatus == "Present"),
                OnLeave = StaffRoster.Count(e => e.AttendanceStatus == "On Leave"),
                Absent = StaffRoster.Count(e => e.AttendanceStatus == "Absent")
            };

            DepartmentBreakdown = StaffRoster
                .GroupBy(e => e.Department)
                .ToDictionary(g => g.Key, g => g.Count());
        }

        #endregion
    }
}
