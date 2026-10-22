/*
 * ============================================
 * FILE: silvercore.js
 * PURPOSE: Main JavaScript file for SilverCore Merchant Administration Platform.
 *          This file handles ALL client-side interactivity:
 *          - Login page tab switching and demo account autofill
 *          - Dynamic date display in topbar
 *          - Chart.js chart initialization (sales trend, category mix, spend history)
 *          - Workforce department filter tabs
 *          - Invoice modal with live GST calculation
 *          - Inventory total value preview
 *          - Place Order shopping cart logic
 *          - Table search/filter functionality
 *          - Bootstrap modal open/close helpers
 * USED BY: All .aspx pages through the Master page references
 * AUTHOR:  SilverCore Dev Team
 * ============================================
 */


/* ====================================================
   SECTION 1: LOGIN PAGE LOGIC
   Handles the Admin/Customer tab toggle on the login
   page, demo account autofill when a card is clicked,
   and the password show/hide toggle button.
   ==================================================== */
function initLoginPage() {
    // Get references to the Admin and Customer tab buttons
    const adminTab = document.getElementById('tab-admin');
    const customerTab = document.getElementById('tab-customer');

    // Get references to the demo account card sections
    const adminDemos = document.getElementById('admin-demos');
    const customerDemos = document.getElementById('customer-demos');

    // Get references to the email and password input fields.
    // IMPORTANT: asp:TextBox with ClientIDMode="Static" renders the HTML id exactly
    // as specified in the ID attribute &mdash; so 'txtEmail' and 'txtPassword' (camelCase).
    const emailInput = document.getElementById('txtEmail');
    const passwordInput = document.getElementById('txtPassword');

    // If there's no admin tab, this is not the login page &mdash; exit early
    if (!adminTab) return;

    /* ------- Tab Switching: Admin -------
       When the Admin tab is clicked, show admin demo cards
       and hide customer demo cards */
    adminTab.addEventListener('click', function () {
        adminTab.classList.add('active');       // highlight Admin tab
        customerTab.classList.remove('active'); // de-highlight Customer tab
        if (adminDemos) adminDemos.style.display = 'grid';   // show admin demos
        if (customerDemos) customerDemos.style.display = 'none'; // hide customer demos
    });

    /* ------- Tab Switching: Customer -------
       When the Customer tab is clicked, show customer demo cards
       and hide admin demo cards */
    customerTab.addEventListener('click', function () {
        customerTab.classList.add('active');    // highlight Customer tab
        adminTab.classList.remove('active');    // de-highlight Admin tab
        if (customerDemos) customerDemos.style.display = 'grid'; // show customer demos
        if (adminDemos) adminDemos.style.display = 'none';       // hide admin demos
    });

    /* ------- Demo Account Autofill -------
       Each demo card has data-email and data-pass attributes.
       Clicking a card auto-fills the login form for quick testing. */
    document.querySelectorAll('.demo-card').forEach(function (card) {
        card.addEventListener('click', function () {
            const email = card.getAttribute('data-email'); // read email from HTML attribute
            const pass = card.getAttribute('data-pass');   // read password from HTML attribute
            if (emailInput) emailInput.value = email;       // fill email field
            if (passwordInput) passwordInput.value = pass;  // fill password field
        });
    });

    /* ------- Password Show/Hide Toggle -------
       Since the field is now type="text" (to allow JS autofill),
       we toggle the 'revealed' CSS class to show/hide the masking.
       The .password-field class applies -webkit-text-security:disc (dots).
       The .revealed class removes the masking to show plain text.
       Uses clean inline SVGs instead of emojis so encoding never breaks. */
    const toggleBtn = document.getElementById('pwd-toggle');
    const svgEye = '<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" style="vertical-align: middle;"><path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"/><circle cx="12" cy="12" r="3"/></svg>';
    const svgEyeOff = '<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" style="vertical-align: middle;"><path d="M17.94 17.94A10.07 10.07 0 0 1 12 20c-7 0-11-8-11-8a18.45 18.45 0 0 1 5.06-5.94M9.9 4.24A9.12 9.12 0 0 1 12 4c7 0 11 8 11 8a18.5 18.5 0 0 1-2.16 3.19m-6.72-1.07a3 3 0 1 1-4.24-4.24"/><line x1="1" y1="1" x2="23" y2="23"/></svg>';

    if (toggleBtn && passwordInput) {
        toggleBtn.addEventListener('click', function () {
            const isHidden = !passwordInput.classList.contains('revealed');
            if (isHidden) {
                passwordInput.classList.add('revealed');    // show plain text
                toggleBtn.innerHTML = svgEyeOff;
            } else {
                passwordInput.classList.remove('revealed'); // mask with dots again
                toggleBtn.innerHTML = svgEye;
            }
        });
    }
}


/* ====================================================
   SECTION 2: TOPBAR DATE DISPLAY
   Automatically shows today's date in the topbar
   in a readable Indian format (e.g., Friday, 16 October 2026).
   This runs on every page that has the admin/customer master.
   ==================================================== */
function initTopbarDate() {
    // Find the element where the date should be displayed
    const el = document.getElementById('topbar-date');
    if (!el) return; // exit if element doesn't exist on this page

    // Get the current date from the browser
    const now = new Date();

    // Format options: show full weekday, day number, month name, and year
    const opts = { weekday: 'long', day: 'numeric', month: 'long', year: 'numeric' };

    // Set the element's text to the formatted date string
    el.textContent = now.toLocaleDateString('en-IN', opts);
}


/* ====================================================
   SECTION 3: ADMIN DASHBOARD CHARTS
   Uses the Chart.js library (loaded from CDN) to draw:
   1. Sales Trend Line Chart &mdash; monthly revenue for 2026
   2. Category Mix Horizontal Bar Chart &mdash; stock by category
   These charts appear on the Admin Overview Dashboard page.
   ==================================================== */
function initDashboardCharts() {

    /* ------- Chart 1: Sales Trend (Line Chart) -------
       Shows monthly revenue in crores (&#8377; Cr) for Jan&ndash;Oct 2026.
       The canvas element with id="salesChart" is defined in Dashboard.aspx */
    const salesCtx = document.getElementById('salesChart');
    if (salesCtx && typeof Chart !== 'undefined') {
        new Chart(salesCtx, {
            type: 'line', // line chart type
            data: {
                // X-axis labels (months)
                labels: ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'],
                datasets: [{
                    label: 'Revenue (\u20B9 Cr)',
                    // Y-axis data values (null means no data yet for those months)
                    data: [4.2, 4.8, 5.1, 4.6, 5.8, 6.2, 6.8, 7.1, 7.4, 7.8, null, null],
                    borderColor: '#3b5bdb',                    // blue line color
                    backgroundColor: 'rgba(59,91,219,0.08)',   // light blue fill under line
                    borderWidth: 2.5,
                    tension: 0.4,   // curve smoothness (0=straight, 1=very curved)
                    fill: true,     // fill area under the line
                    pointRadius: 0, // hide data point dots (cleaner look)
                    pointHoverRadius: 5 // show dot when hovering
                }]
            },
            options: {
                responsive: true,            // chart resizes with container
                maintainAspectRatio: false,  // allows custom height via CSS
                plugins: { legend: { display: false } }, // hide legend (label not needed)
                scales: {
                    x: {
                        grid: { display: false }, // no vertical grid lines
                        ticks: { font: { size: 11 }, color: '#94a3b8' }
                    },
                    y: {
                        grid: { color: '#f1f5f9' }, // light horizontal grid lines
                        ticks: { font: { size: 11 }, color: '#94a3b8' },
                        min: 0,
                        max: 9
                    }
                }
            }
        });
    }

    /* ------- Chart 2: Category Mix (Horizontal Bar Chart) -------
       Shows how many units are in each silver product category.
       Uses indexAxis: 'y' to make bars go horizontally.
       The canvas element id="categoryChart" is in Dashboard.aspx */
    const catCtx = document.getElementById('categoryChart');
    if (catCtx && typeof Chart !== 'undefined') {
        new Chart(catCtx, {
            type: 'bar', // bar chart type
            data: {
                labels: ['Bullion', 'Coins', 'Jewelry', 'Utensils', 'Granules'], // category names
                datasets: [{
                    data: [2096, 640, 323, 189, 38], // number of units per category
                    backgroundColor: '#3b5bdb',  // uniform blue color for all bars
                    borderRadius: 4,             // rounded bar corners
                    borderSkipped: false,        // round all sides
                    barThickness: 14,            // fixed bar height in pixels
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                indexAxis: 'y', // KEY: makes bars horizontal instead of vertical
                plugins: { legend: { display: false } },
                scales: {
                    x: {
                        grid: { color: '#f1f5f9' },
                        ticks: { font: { size: 11 }, color: '#94a3b8' }
                    },
                    y: {
                        grid: { display: false },
                        ticks: { font: { size: 11 }, color: '#64748b' }
                    }
                }
            }
        });
    }
}


/* ====================================================
   SECTION 4: CUSTOMER DASHBOARD SPEND CHART
   Draws a green area line chart showing monthly order
   spend history for the logged-in customer (Priya Mehta).
   Appears on the Customer Portal Dashboard page.
   ==================================================== */
function initCustomerChart() {
    // Find the canvas element for the customer spend history chart
    const ctx = document.getElementById('spendChart');
    if (!ctx || typeof Chart === 'undefined') return; // exit if not on customer dashboard

    new Chart(ctx, {
        type: 'line',
        data: {
            labels: ['Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul'], // 6 months shown
            datasets: [{
                label: 'Order Value (\u20B9)',
                // Monthly order values in Indian Rupees
                data: [35000, 46200, 62000, 38400, 124000, 88000],
                borderColor: '#10b981',                    // green line (customer theme)
                backgroundColor: 'rgba(16,185,129,0.08)', // light green fill
                borderWidth: 2.5,
                tension: 0.4,  // smooth curve
                fill: true,
                pointRadius: 0,
                pointHoverRadius: 5,
                pointHoverBackgroundColor: '#10b981'
            }]
        },
        options: {
            responsive: true,
            maintainAspectRatio: false,
            plugins: { legend: { display: false } },
            scales: {
                x: {
                    grid: { display: false },
                    ticks: { font: { size: 11 }, color: '#94a3b8' }
                },
                y: {
                    grid: { color: '#f1f5f9' },
                    ticks: {
                        font: { size: 11 },
                        color: '#94a3b8',
                        // Custom formatter: converts raw numbers to readable format
                        // e.g., 100000 becomes &#8377;1L, 35000 becomes &#8377;35K
                        callback: function(v) {
                            if (v >= 100000) return '\u20B9' + (v/100000).toFixed(0) + 'L';
                            if (v >= 1000) return '\u20B9' + (v/1000).toFixed(0) + 'K';
                            return '\u20B9' + v;
                        }
                    }
                }
            }
        }
    });
}


/* ====================================================
   SECTION 5: WORKFORCE DEPARTMENT FILTER TABS
   On the Workforce page, clicking a department tab
   (Operations, Quality, Sales, etc.) shows only employees
   from that department and hides all others.
   Uses the data-dept attribute on each table row for matching.
   ==================================================== */
function initDeptTabs() {
    // Select all department tab buttons
    const tabs = document.querySelectorAll('.dept-tab');
    // Select all employee table rows (each has data-dept attribute)
    const rows = document.querySelectorAll('.emp-row');

    tabs.forEach(function (tab) {
        tab.addEventListener('click', function () {
            // Remove 'active' class from all tabs first
            tabs.forEach(t => t.classList.remove('active'));
            // Add 'active' class to the clicked tab
            tab.classList.add('active');

            // Get the department filter value from the tab's data attribute
            const filter = tab.getAttribute('data-dept');

            // Show/hide each employee row based on their department
            rows.forEach(function (row) {
                if (filter === 'all') {
                    row.style.display = ''; // show all employees
                } else {
                    // Compare the row's dept to the filter (case-insensitive)
                    const dept = row.getAttribute('data-dept') || '';
                    row.style.display = dept.toLowerCase() === filter.toLowerCase() ? '' : 'none';
                }
            });
        });
    });
}


/* ====================================================
   SECTION 6: INVOICE MODAL - DYNAMIC LINE ITEMS
   On the Create Invoice modal, users can add multiple
   line items (products). Each row lets them pick an item,
   enter quantity, and the subtotal auto-calculates.
   GST (3%) and Grand Total update live as items change.
   ==================================================== */
function initInvoiceModal() {
    // Counter to track how many line item rows have been added
    let lineCount = 1;

    // Find the "Add Line Item" button
    const addLineBtn = document.getElementById('add-line-btn');
    if (!addLineBtn) return; // exit if not on the Invoices page

    /* ------- Add New Line Item Row -------
       When "+ Add Line Item" is clicked, a new row with
       item dropdown, quantity, subtotal, and remove button is added */
    addLineBtn.addEventListener('click', function () {
        lineCount++; // increment counter for unique IDs
        const container = document.getElementById('line-items-container');

        // Create a new div element for the line item row
        const row = document.createElement('div');
        row.className = 'line-item-row mt-8';
        row.id = 'line-' + lineCount; // unique ID like "line-2", "line-3", etc.

        // Build the HTML for the new row
        // Each option value is the unit price of the item (used for calculation)
        row.innerHTML = `
            <select class="form-control line-item-select" onchange="calcInvoiceLine(${lineCount})">
                <option value="">Select item...</option>
                <option value="308">999 Fine Silver Bar 1kg \u2014 999 Fine</option>
                <option value="154">999 Fine Silver Bar 500g \u2014 999 Fine</option>
                <option value="132">925 Sterling Chain \u2013 18" \u2014 925 Sterling</option>
                <option value="196">925 Sterling Bracelet Set \u2014 925 Sterling</option>
                <option value="320">Dinner Spoon Set (6pc) \u2014 800 Silver</option>
                <option value="39">1oz Silver Eagle Coin \u2014 999 Fine</option>
                <option value="1156">Fine Silver Granules \u2014 999.9 Fine</option>
                <option value="70">Filigree Pendant \u2014 925 Sterling</option>
                <option value="39">999 Fine Silver Round 1oz \u2014 999 Fine</option>
            </select>
            <input type="number" class="form-control line-item-qty" id="qty-${lineCount}" min="1" value="1" onchange="calcInvoiceLine(${lineCount})">
            <input type="text" class="form-control" id="sub-${lineCount}" placeholder="\u20B90" readonly>
            <button type="button" class="remove-line-btn" onclick="removeLine(${lineCount})">\u00D7</button>
        `;
        container.appendChild(row); // add the new row to the container
    });

    // Calculate totals for the initial first line item
    calcInvoiceTotals();
}

/* ------- Calculate Subtotal for One Line -------
   Called when an item is selected or quantity changes.
   Reads the item price from the select's value, multiplies
   by quantity, and updates the subtotal display field. */
function calcInvoiceLine(n) {
    const sel = document.querySelector('#line-' + n + ' .line-item-select'); // item dropdown
    const qty = document.getElementById('qty-' + n);   // quantity input
    const sub = document.getElementById('sub-' + n);   // subtotal display field
    if (!sel || !qty || !sub) return;

    const price = parseFloat(sel.value) || 0; // unit price from dropdown option value
    const q = parseInt(qty.value) || 1;       // quantity entered by user
    const total = price * q;                  // line total = price &times; quantity

    // Display formatted subtotal (e.g., "&#8377;1,560")
    sub.value = total > 0 ? '\u20B9' + total.toLocaleString('en-IN') : '';
    calcInvoiceTotals(); // recalculate grand total whenever a line changes
}

/* ------- Calculate Grand Total with GST -------
   Adds up all line item subtotals, applies 3% GST,
   and shows Subtotal, GST, and Total in the modal footer. */
function calcInvoiceTotals() {
    // Get all item dropdowns and quantity inputs across all line rows
    const selects = document.querySelectorAll('.line-item-select');
    const qtys = document.querySelectorAll('.line-item-qty');
    let subtotal = 0;

    // Loop through each line and add its value to subtotal
    selects.forEach(function (sel, i) {
        const price = parseFloat(sel.value) || 0;
        const q = parseInt(qtys[i] ? qtys[i].value : 1) || 1;
        subtotal += price * q;
    });

    const gst = Math.round(subtotal * 0.03);  // GST = 3% of subtotal (rounded)
    const total = subtotal + gst;              // Grand Total = Subtotal + GST

    // Update the display elements in the modal
    const subEl = document.getElementById('inv-subtotal');
    const gstEl = document.getElementById('inv-gst');
    const totEl = document.getElementById('inv-total');

    if (subEl) subEl.textContent = '\u20B9' + subtotal.toLocaleString('en-IN');
    if (gstEl) gstEl.textContent = '\u20B9' + gst.toLocaleString('en-IN');
    if (totEl) totEl.textContent = '\u20B9' + total.toLocaleString('en-IN');
}

/* ------- Remove a Line Item Row -------
   Called by the &times; button on each line item row.
   Removes that row from the DOM and recalculates totals. */
function removeLine(n) {
    const row = document.getElementById('line-' + n);
    if (row) row.remove(); // remove the row element from the page
    calcInvoiceTotals();   // recalculate totals after removal
}


/* ====================================================
   SECTION 7: INVENTORY - TOTAL VALUE PREVIEW
   On the Add/Edit Inventory Item modal, shows a live
   preview of "Total Stock Value = Qty &times; Price = &#8377;X"
   as the user types in quantity and price fields.
   ==================================================== */
function calcInventoryTotal() {
    // Read quantity and price from their input fields
    const qty = parseFloat(document.getElementById('inv-qty') ? document.getElementById('inv-qty').value : 0) || 0;
    const price = parseFloat(document.getElementById('inv-price') ? document.getElementById('inv-price').value : 0) || 0;
    const total = qty * price; // calculate total stock value

    // Update the preview text in the modal
    const previewEl = document.getElementById('inv-total-preview');
    if (previewEl) {
        previewEl.textContent = total > 0
            ? `Total Stock Value = ${qty} \u00D7 \u20B9${price} = \u20B9${total.toLocaleString('en-IN')}`
            : 'Total Stock Value = 0 \u00D7 \u20B90 = \u20B90';
    }
}


/* ====================================================
   SECTION 8: PLACE ORDER - SHOPPING CART
   Used on the Customer Portal "Place Order" page.
   Manages a cart object (key = item ID, value = item details).
   Supports adding items, removing items, and displaying the cart.
   When "Place Order" is clicked, shows a success screen.
   ==================================================== */

// Cart object: stores items the customer has added
// Format: { 'SLV-0041': { name: '...', price: 308, qty: 2 }, ... }
const cart = {};

// Master price list for all inventory items
// These prices match the database/inventory data
const itemPrices = {
    'SLV-0041': { name: '999 Fine Silver Bar 1kg', price: 308 },
    'SLV-0042': { name: '999 Fine Silver Bar 500g', price: 154 },
    'SLV-0043': { name: '925 Sterling Chain \u201318"', price: 132 },
    'SLV-0044': { name: '925 Sterling Bracelet Set', price: 196 },
    'SLV-0045': { name: 'Dinner Spoon Set (6pc)', price: 320 },
    'SLV-0046': { name: '1oz Silver Eagle Coin', price: 39 },
    'SLV-0047': { name: 'Fine Silver Granules', price: 1156 },
    'SLV-0049': { name: 'Filigree Pendant', price: 70 },
    'SLV-0050': { name: '999 Fine Silver Round 1oz', price: 39 }
};

/* ------- Add Item to Cart -------
   Called when "Add to Order" button on a product card is clicked.
   If item already exists in cart, increments quantity.
   Otherwise, adds a new entry. Then re-renders the cart panel. */
function addToCart(id) {
    const item = itemPrices[id];
    if (!item) return; // exit if item ID not found in price list

    if (cart[id]) {
        cart[id].qty += 1; // item already in cart &mdash; increase quantity
    } else {
        cart[id] = { name: item.name, price: item.price, qty: 1 }; // new cart entry
    }

    renderCart(); // update the cart display panel
}

/* ------- Remove Item from Cart -------
   Called by the &times; button next to each cart item.
   Deletes the item from the cart object and re-renders. */
function removeFromCart(id) {
    delete cart[id]; // remove item from cart object
    renderCart();    // update the cart display
}

/* ------- Render the Cart Panel -------
   Reads the current cart object and updates the cart
   display panel with all items, quantities, prices, and total.
   Shows empty state when cart has no items. */
function renderCart() {
    const cartBody = document.getElementById('cart-body');       // container for cart items
    const cartEmpty = document.getElementById('cart-empty');     // empty state message
    const cartFooter = document.getElementById('cart-footer');   // total + place order button
    const cartTotal = document.getElementById('cart-total');     // grand total display

    if (!cartBody) return; // exit if not on the Place Order page

    const ids = Object.keys(cart); // get array of item IDs in cart

    // If cart is empty, show empty state and hide footer
    if (ids.length === 0) {
        if (cartEmpty) cartEmpty.style.display = 'block';
        if (cartFooter) cartFooter.style.display = 'none';
        cartBody.innerHTML = '';
        return;
    }

    // Cart has items &mdash; hide empty state and show footer
    if (cartEmpty) cartEmpty.style.display = 'none';
    if (cartFooter) cartFooter.style.display = 'flex';

    let html = '';    // HTML string to build cart items
    let total = 0;    // accumulator for grand total

    // Build HTML for each item in the cart
    ids.forEach(function (id) {
        const item = cart[id];
        const subtotal = item.price * item.qty; // line total
        total += subtotal;
        html += `<div class="cart-item">
            <div>
                <div class="cart-item-name">${item.name}</div>
                <div style="font-size:11.5px;color:#94a3b8;">\u00D7${item.qty}</div>
            </div>
            <div style="display:flex;align-items:center;gap:8px;">
                <span class="cart-item-price">\u20B9${subtotal.toLocaleString('en-IN')}</span>
                <button class="cart-remove" onclick="removeFromCart('${id}')">\u00D7</button>
            </div>
        </div>`;
    });

    cartBody.innerHTML = html; // inject all cart items into the DOM
    if (cartTotal) cartTotal.textContent = '\u20B9' + total.toLocaleString('en-IN'); // show total
}

/* ------- Place Order -------
   Called when "Place Order" button is clicked.
   Validates cart is not empty, builds the order summary,
   then switches from the catalog view to the success screen. */
function placeOrder() {
    if (Object.keys(cart).length === 0) {
        alert('Please add items to your cart first.');
        return;
    }

    // Build the order summary for the success screen
    const summaryEl = document.getElementById('order-summary-lines');
    if (summaryEl) {
        let html = '';
        let total = 0;
        Object.values(cart).forEach(function (item) {
            const sub = item.price * item.qty;
            total += sub;
            html += `<div class="summary-line"><span>${item.name} \u00D7${item.qty}</span><span>\u20B9${sub.toLocaleString('en-IN')}</span></div>`;
        });
        html += `<div class="summary-line total"><span>Total</span><span>\u20B9${total.toLocaleString('en-IN')}</span></div>`;
        summaryEl.innerHTML = html;
    }

    // Hide the product catalog section
    const placeSection = document.getElementById('place-section');
    // Show the success confirmation section
    const successSection = document.getElementById('success-section');
    if (placeSection) placeSection.style.display = 'none';
    if (successSection) successSection.style.display = 'block';
}

/* ------- Place Another Order -------
   Called by "Place Another Order" button on success screen.
   Resets the cart and goes back to the catalog view. */
function placeAnother() {
    const placeSection = document.getElementById('place-section');
    const successSection = document.getElementById('success-section');
    if (placeSection) placeSection.style.display = 'block';   // show catalog again
    if (successSection) successSection.style.display = 'none'; // hide success screen
    Object.keys(cart).forEach(k => delete cart[k]); // clear all items from cart
    renderCart(); // render empty cart
}


/* ====================================================
   SECTION 9: TABLE SEARCH FILTER
   A reusable function that adds a live search/filter
   to any data table. As the user types, rows that don't
   match are hidden. Works on all management pages.
   Parameters:
     inputId - the ID of the search <input> element
     tableId - the ID of the <table> to filter
   ==================================================== */
function filterTable(inputId, tableId) {
    const input = document.getElementById(inputId);   // search box
    const table = document.getElementById(tableId);   // data table
    if (!input || !table) return; // exit if either element doesn't exist

    // Listen for any keypress in the search box
    input.addEventListener('keyup', function () {
        const q = input.value.toLowerCase(); // search query (lowercase for case-insensitive matching)
        const rows = table.querySelectorAll('tbody tr'); // all data rows

        // Check each row &mdash; if it contains the query text, show it; otherwise hide it
        rows.forEach(function (row) {
            row.style.display = row.textContent.toLowerCase().includes(q) ? '' : 'none';
        });
    });
}


/* ====================================================
   SECTION 10: BOOTSTRAP MODAL HELPERS
   Convenience functions to programmatically open or close
   Bootstrap 5 modals from anywhere in the application.
   Bootstrap 5 uses its own JS API (bootstrap.Modal)
   to control modal visibility.
   ==================================================== */

/* Open a modal by its HTML element ID */
function openModal(id) {
    const el = document.getElementById(id);
    if (!el) return;
    const bsModal = new bootstrap.Modal(el); // create Bootstrap modal instance
    bsModal.show(); // show the modal
}

/* Close a modal by its HTML element ID */
function closeModal(id) {
    const el = document.getElementById(id);
    if (!el) return;
    const bsModal = bootstrap.Modal.getInstance(el); // get existing instance
    if (bsModal) bsModal.hide(); // hide the modal
}


/* ====================================================
   SECTION 11: PAGE INITIALIZATION
   This block runs after the entire HTML page has loaded
   (DOMContentLoaded event). It calls all init functions
   so that each feature is properly set up for the
   current page.
   ==================================================== */
document.addEventListener('DOMContentLoaded', function () {

    // Login page setup (tabs, autofill, password toggle)
    initLoginPage();

    // Show today's date in the topbar on all pages
    initTopbarDate();

    // Initialize admin dashboard charts (only runs if canvas elements exist)
    initDashboardCharts();

    // Initialize customer spend chart (only runs on customer dashboard)
    initCustomerChart();

    // Initialize workforce department filter tabs
    initDeptTabs();

    // Initialize invoice line item controls
    initInvoiceModal();

    /* ------- Search Filters for Each Page's Table -------
       Each call connects a search input to a data table.
       If the element IDs don't exist on the current page,
       the filterTable() function safely exits without error. */
    filterTable('inv-search', 'inventory-table');        // Inventory page
    filterTable('cust-search', 'customers-table');       // Customers page
    filterTable('sup-search', 'suppliers-table');        // Suppliers page
    filterTable('emp-search', 'workforce-table');        // Workforce page
    filterTable('inv-invoice-search', 'invoices-table'); // Invoices page
});
