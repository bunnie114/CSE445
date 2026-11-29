<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="StaffPage.aspx.cs" Inherits="Staff.StaffPage" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>Pharmacy Staff Portal</title>
    <meta name="viewport" content="width=device-width, initial-scale=1" />

    <style>
        /* Colors match the Default and Member pages (#a60029 maroon). */
        body {
            font-family: Arial, sans-serif;
            background-color: #f6f6f6;
            margin: 0;
            color: #333;
        }

        .header {
            background-color: #a60029;
            color: white;
            padding: 20px 40px;
            display: flex;
            flex-wrap: wrap;
            justify-content: space-between;
            align-items: center;
            gap: 15px;
        }

        .header h1 { margin: 0 0 6px 0; }
        .header p { margin: 0; }

        .header .button {
            background-color: white;
            color: #a60029;
        }

        .container {
            max-width: 1000px;
            margin: 25px auto;
            padding: 0 20px;
        }

        .section {
            background-color: white;
            padding: 25px;
            margin-bottom: 20px;
            border-radius: 8px;
            border: 1px solid #ddd;
        }

        .section h2 { margin-top: 0; }

        .intro ul { margin: 10px 0; padding-left: 22px; line-height: 1.6; }

        .stats {
            display: flex;
            flex-wrap: wrap;
            gap: 12px;
            margin-top: 15px;
        }

        .stat {
            background-color: #fbeef1;
            border-left: 4px solid #a60029;
            padding: 10px 15px;
            border-radius: 4px;
        }

        /* ---------- Tabs ---------- */
        .tabs {
            display: flex;
            flex-wrap: wrap;
            gap: 6px;
            border-bottom: 3px solid #a60029;
            margin-bottom: 0;
        }

        .tab-btn {
            background-color: #e9e9e9;
            color: #333;
            border: none;
            border-radius: 6px 6px 0 0;
            padding: 11px 18px;
            font-size: 15px;
            font-weight: bold;
            cursor: pointer;
        }

        .tab-btn:hover { background-color: #dcdcdc; }

        .tab-btn.active {
            background-color: #a60029;
            color: white;
        }

        .tab-panel {
            display: none;
            border-top-left-radius: 0;
            border-top-right-radius: 0;
            border-top: none;
        }

        .tab-panel.active { display: block; }

        /* ---------- Forms ---------- */
        .grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(280px, 1fr));
            gap: 18px;
        }

        .card {
            border: 1px solid #e3e3e3;
            border-radius: 6px;
            padding: 15px 18px;
            background-color: #fcfcfc;
        }

        .card h3 { margin-top: 0; color: #a60029; font-size: 17px; }
        .card p.hint { margin: 0 0 8px 0; font-size: 13px; color: #666; }

        label { font-weight: bold; font-size: 14px; }

        .input-box {
            width: 100%;
            padding: 9px;
            border: 1px solid #ccc;
            border-radius: 5px;
            margin: 5px 0 10px 0;
            box-sizing: border-box;
            font-family: Arial, sans-serif;
            font-size: 14px;
        }

        .button {
            padding: 10px 18px;
            border: none;
            border-radius: 5px;
            font-weight: bold;
            font-size: 15px;
            cursor: pointer;
            margin: 4px 8px 4px 0;
        }

        .page-btn { background-color: #a60029; color: white; }
        .page-btn:hover { background-color: #800020; }
        .danger-btn { background-color: #555; color: white; }
        .danger-btn:hover { background-color: #333; }

        .result {
            display: block;
            margin-top: 8px;
            line-height: 1.5;
            overflow-wrap: anywhere;
        }

        .msg-ok { color: #1d7a35; font-weight: bold; }
        .msg-err { color: #b00020; font-weight: bold; }

        /* ---------- Tables ---------- */
        table.data {
            width: 100%;
            border-collapse: collapse;
            margin: 8px 0 18px 0;
            font-size: 14px;
        }

        table.data th {
            background-color: #a60029;
            color: white;
            text-align: left;
            padding: 8px;
        }

        table.data td {
            border-bottom: 1px solid #e3e3e3;
            padding: 8px;
        }

        table.data tr:nth-child(even) td { background-color: #faf4f5; }
        td.low { color: #b00020; font-weight: bold; }

        pre.json {
            background-color: #f3f3f3;
            padding: 10px;
            border-radius: 5px;
            white-space: pre-wrap;
            overflow-wrap: anywhere;
            min-height: 20px;
        }

        @media (max-width: 600px) {
            .header { padding: 18px 16px; }
            .container { padding: 0 12px; }
            .section { padding: 18px 14px; }
            .tab-btn { flex: 1 1 45%; }
        }
    </style>
</head>

<body>
    <form id="form1" runat="server">
        <%-- Remembers which tab was open so it stays open after a postback. --%>
        <asp:HiddenField ID="ActiveTab" runat="server" Value="tab-view" />

        <div class="header">
            <div>
                <h1>Pharmacy Staff Portal</h1>
                <p>Signed in as <strong><asp:Label ID="lblUsername" runat="server" /></strong> (Staff)</p>
            </div>
            <div>
                <asp:Button ID="DefaultBtn" CssClass="button" runat="server" Text="Default Page"
                    OnClick="DefaultBtn_Click" CausesValidation="false" />
                <asp:Button ID="LogoutBtn" CssClass="button" runat="server" Text="Logout"
                    OnClick="LogoutBtn_Click" CausesValidation="false" />
            </div>
        </div>

        <div class="container">

            <!-- ================= Introduction: what this page offers ================= -->
            <div class="section intro">
                <h2>What you can do on this page</h2>
                <p>This page is only available to authorized staff (accounts stored in <code>Staff.xml</code>).
                   Pick a tab below to work with the pharmacy store system:</p>
                <ul>
                    <li><strong>View Inventory</strong> &ndash; see every store and its stock, look up a single store or product,
                        and find low-stock products (Inventory Management SOAP service).</li>
                    <li><strong>Manage Inventory</strong> &ndash; add stores and products, restock or sell products,
                        balance a product across stores, and remove products or stores.</li>
                    <li><strong>Store Notes</strong> &ndash; save and look up notes about a store or product
                        (Notes RESTful service, stored in <code>notes.xml</code>).</li>
                    <li><strong>Preferred Store</strong> &ndash; remember the store you work at in a cookie so its ID is filled in
                        for you automatically.</li>
                    <li><strong>Staff Accounts</strong> &ndash; add a new staff member. The password is hashed with our
                        PasswordHashLibrary DLL before it is saved to <code>Staff.xml</code>.</li>
                </ul>
                <div class="stats">
                    <div class="stat">Preferred store: <strong><asp:Label ID="lblPreferredStore" runat="server" /></strong></div>
                    <div class="stat">Visitor sessions since app start (Global.asax): <strong><asp:Label ID="lblVisits" runat="server" /></strong></div>
                </div>
            </div>

            <!-- ================= Tab buttons ================= -->
            <div class="tabs" role="tablist">
                <button type="button" class="tab-btn" data-tab="tab-view">View Inventory</button>
                <button type="button" class="tab-btn" data-tab="tab-manage">Manage Inventory</button>
                <button type="button" class="tab-btn" data-tab="tab-notes">Store Notes</button>
                <button type="button" class="tab-btn" data-tab="tab-store">Preferred Store</button>
                <button type="button" class="tab-btn" data-tab="tab-staff">Staff Accounts</button>
            </div>

            <!-- ================= TAB 1: View inventory (read operations) ================= -->
            <div id="tab-view" class="section tab-panel">
                <h2>View Inventory</h2>

                <div class="card">
                    <h3>All Stores</h3>
                    <p class="hint">Calls <code>getInventory()</code> and shows every store with its products.
                        Products with fewer than 10 units are shown in red.</p>
                    <asp:Button ID="btnGetInventory" runat="server" Text="Load Full Inventory"
                        CssClass="page-btn button" OnClick="btnGetInventory_Click" />
                    <asp:Label ID="lblInventoryMsg" runat="server" CssClass="result" />
                    <asp:Literal ID="litInventory" runat="server" />
                </div>
                <br />

                <div class="grid">
                    <div class="card">
                        <h3>Look Up a Store</h3>
                        <p class="hint"><code>getStore(storeId)</code></p>
                        <label for="txtViewStoreId">Store ID</label>
                        <asp:TextBox ID="txtViewStoreId" runat="server" CssClass="input-box" placeholder="e.g. 5001" />
                        <asp:Button ID="btnGetStore" runat="server" Text="Get Store" CssClass="page-btn button" OnClick="btnGetStore_Click" />
                        <asp:Label ID="lblStoreMsg" runat="server" CssClass="result" />
                        <asp:Literal ID="litStore" runat="server" />
                    </div>

                    <div class="card">
                        <h3>Look Up a Product</h3>
                        <p class="hint"><code>getProduct(storeId, productName)</code></p>
                        <label for="txtProdStoreId">Store ID</label>
                        <asp:TextBox ID="txtProdStoreId" runat="server" CssClass="input-box" placeholder="e.g. 5001" />
                        <label for="txtProdName">Product Name</label>
                        <asp:TextBox ID="txtProdName" runat="server" CssClass="input-box" placeholder="e.g. Bandages" />
                        <asp:Button ID="btnGetProduct" runat="server" Text="Get Product" CssClass="page-btn button" OnClick="btnGetProduct_Click" />
                        <asp:Label ID="lblProductMsg" runat="server" CssClass="result" />
                    </div>

                    <div class="card">
                        <h3>Low-Stock Report</h3>
                        <p class="hint"><code>lowStock(storeId, threshold)</code> &ndash; products with quantity below the threshold.</p>
                        <label for="txtLowStoreId">Store ID</label>
                        <asp:TextBox ID="txtLowStoreId" runat="server" CssClass="input-box" placeholder="e.g. 5001" />
                        <label for="txtThreshold">Threshold</label>
                        <asp:TextBox ID="txtThreshold" runat="server" CssClass="input-box" Text="10" TextMode="Number" />
                        <asp:Button ID="btnLowStock" runat="server" Text="Find Low Stock" CssClass="page-btn button" OnClick="btnLowStock_Click" />
                        <asp:Label ID="lblLowMsg" runat="server" CssClass="result" />
                        <asp:Literal ID="litLowStock" runat="server" />
                    </div>
                </div>
            </div>

            <!-- ================= TAB 2: Manage inventory (create / update / delete) ================= -->
            <div id="tab-manage" class="section tab-panel">
                <h2>Manage Inventory</h2>
                <div class="grid">
                    <div class="card">
                        <h3>Add a Store</h3>
                        <p class="hint"><code>addStore(storeId)</code></p>
                        <label for="txtAddStoreId">New Store ID</label>
                        <asp:TextBox ID="txtAddStoreId" runat="server" CssClass="input-box" placeholder="e.g. 5003" />
                        <asp:Button ID="btnAddStore" runat="server" Text="Add Store" CssClass="page-btn button" OnClick="btnAddStore_Click" />
                        <asp:Label ID="lblAddStoreMsg" runat="server" CssClass="result" />
                    </div>

                    <div class="card">
                        <h3>Add a Product</h3>
                        <p class="hint"><code>addProduct(storeId, productId, productName, quantity)</code></p>
                        <label for="txtAddProdStore">Store ID</label>
                        <asp:TextBox ID="txtAddProdStore" runat="server" CssClass="input-box" />
                        <label for="txtAddProdId">Product ID</label>
                        <asp:TextBox ID="txtAddProdId" runat="server" CssClass="input-box" placeholder="e.g. P100" />
                        <label for="txtAddProdName">Product Name</label>
                        <asp:TextBox ID="txtAddProdName" runat="server" CssClass="input-box" placeholder="e.g. Bandages" />
                        <label for="txtAddProdQty">Starting Quantity</label>
                        <asp:TextBox ID="txtAddProdQty" runat="server" CssClass="input-box" Text="0" TextMode="Number" />
                        <asp:Button ID="btnAddProduct" runat="server" Text="Add Product" CssClass="page-btn button" OnClick="btnAddProduct_Click" />
                        <asp:Label ID="lblAddProductMsg" runat="server" CssClass="result" />
                    </div>

                    <div class="card">
                        <h3>Restock or Sell</h3>
                        <p class="hint"><code>restockProduct(...)</code> / <code>sellProduct(...)</code></p>
                        <label for="txtQtyStore">Store ID</label>
                        <asp:TextBox ID="txtQtyStore" runat="server" CssClass="input-box" />
                        <label for="txtQtyProduct">Product Name</label>
                        <asp:TextBox ID="txtQtyProduct" runat="server" CssClass="input-box" />
                        <label for="txtQtyAmount">Amount</label>
                        <asp:TextBox ID="txtQtyAmount" runat="server" CssClass="input-box" TextMode="Number" />
                        <asp:Button ID="btnRestock" runat="server" Text="Restock" CssClass="page-btn button" OnClick="btnRestock_Click" />
                        <asp:Button ID="btnSell" runat="server" Text="Sell" CssClass="page-btn button" OnClick="btnSell_Click" />
                        <asp:Label ID="lblQtyMsg" runat="server" CssClass="result" />
                    </div>

                    <div class="card">
                        <h3>Balance a Product</h3>
                        <p class="hint"><code>balanceProduct(productName)</code> &ndash; spreads the total quantity evenly
                            across every store that carries it.</p>
                        <label for="txtBalanceProduct">Product Name</label>
                        <asp:TextBox ID="txtBalanceProduct" runat="server" CssClass="input-box" />
                        <asp:Button ID="btnBalance" runat="server" Text="Balance" CssClass="page-btn button" OnClick="btnBalance_Click" />
                        <asp:Label ID="lblBalanceMsg" runat="server" CssClass="result" />
                    </div>

                    <div class="card">
                        <h3>Remove a Product</h3>
                        <p class="hint"><code>removeProduct(storeId, productName)</code></p>
                        <label for="txtRemProdStore">Store ID</label>
                        <asp:TextBox ID="txtRemProdStore" runat="server" CssClass="input-box" />
                        <label for="txtRemProdName">Product Name</label>
                        <asp:TextBox ID="txtRemProdName" runat="server" CssClass="input-box" />
                        <asp:Button ID="btnRemoveProduct" runat="server" Text="Remove Product" CssClass="danger-btn button"
                            OnClick="btnRemoveProduct_Click" OnClientClick="return confirm('Remove this product from the store?');" />
                        <asp:Label ID="lblRemProdMsg" runat="server" CssClass="result" />
                    </div>

                    <div class="card">
                        <h3>Remove a Store</h3>
                        <p class="hint"><code>removeStore(storeId)</code> &ndash; its stock is moved to other stores that carry the same products.</p>
                        <label for="txtRemStoreId">Store ID</label>
                        <asp:TextBox ID="txtRemStoreId" runat="server" CssClass="input-box" />
                        <asp:Button ID="btnRemoveStore" runat="server" Text="Remove Store" CssClass="danger-btn button"
                            OnClick="btnRemoveStore_Click" OnClientClick="return confirm('Remove this store from the system?');" />
                        <asp:Label ID="lblRemStoreMsg" runat="server" CssClass="result" />
                    </div>
                </div>
            </div>

            <!-- ================= TAB 3: Store notes (RESTful Notes service) ================= -->
            <div id="tab-notes" class="section tab-panel">
                <h2>Store Notes</h2>
                <p>Notes are saved through the Notes RESTful service (<code>NotesService.ashx</code>):
                   <code>POST</code> (title, text) saves or overwrites a note and <code>GET ?title=</code> returns it as JSON.
                   Titles are not case-sensitive. Tip: use titles like <em>Store 5001</em> or <em>Store 5001 - Bandages</em>.</p>
                <div class="grid">
                    <div class="card">
                        <h3>Save a Note</h3>
                        <label for="noteTitle">Title</label>
                        <input type="text" id="noteTitle" class="input-box" maxlength="100" />
                        <label for="noteText">Note</label>
                        <textarea id="noteText" class="input-box" rows="5" maxlength="2000"></textarea>
                        <button type="button" class="page-btn button" onclick="saveNote()">Save Note</button>
                    </div>
                    <div class="card">
                        <h3>Find a Note</h3>
                        <label for="searchTitle">Title</label>
                        <input type="text" id="searchTitle" class="input-box" maxlength="100" />
                        <button type="button" class="page-btn button" onclick="retrieveNote()">Find Note</button>
                        <div id="noteFound" class="result"></div>
                    </div>
                </div>
                <h3>Service Response</h3>
                <pre id="noteResult" class="json">Results will appear here.</pre>
            </div>

            <!-- ================= TAB 4: Preferred store (cookie) ================= -->
            <div id="tab-store" class="section tab-panel">
                <h2>Preferred Store</h2>
                <p>Your preferred store is saved in a cookie for 30 days. When you come back, its Store ID is
                   filled in automatically on the inventory forms and the note title.</p>
                <div class="grid">
                    <div class="card">
                        <h3>Save Preferred Store</h3>
                        <label for="txtPrefStoreId">Store ID</label>
                        <asp:TextBox ID="txtPrefStoreId" runat="server" CssClass="input-box" MaxLength="50" placeholder="e.g. 5001" />
                        <label for="txtPrefStoreName">Store Name</label>
                        <asp:TextBox ID="txtPrefStoreName" runat="server" CssClass="input-box" MaxLength="50" placeholder="e.g. Main Street" />
                        <asp:Button ID="btnSaveStore" runat="server" Text="Save" CssClass="page-btn button" OnClick="btnSaveStore_Click" />
                        <asp:Button ID="btnClearStore" runat="server" Text="Clear" CssClass="danger-btn button" OnClick="btnClearStore_Click" />
                        <asp:Label ID="lblPrefMsg" runat="server" CssClass="result" />
                    </div>
                </div>
            </div>

            <!-- ================= TAB 5: Staff accounts (writes Staff.xml) ================= -->
            <div id="tab-staff" class="section tab-panel">
                <h2>Staff Accounts</h2>
                <div class="grid">
                    <div class="card">
                        <h3>Add a New Staff Member</h3>
                        <p class="hint">Username: 2&ndash;30 letters, numbers, <code>.</code> <code>_</code> or <code>-</code>.
                           Password: at least 7 characters with an uppercase letter, a lowercase letter, a number and a special character.</p>
                        <label for="txtNewUsername">Username</label>
                        <asp:TextBox ID="txtNewUsername" runat="server" CssClass="input-box" MaxLength="30" />
                        <label for="txtNewEmail">Email</label>
                        <asp:TextBox ID="txtNewEmail" runat="server" CssClass="input-box" TextMode="Email" MaxLength="100" />
                        <label for="txtNewPassword">Password</label>
                        <asp:TextBox ID="txtNewPassword" runat="server" CssClass="input-box" TextMode="Password" />
                        <label for="txtNewConfirm">Confirm Password</label>
                        <asp:TextBox ID="txtNewConfirm" runat="server" CssClass="input-box" TextMode="Password" />
                        <asp:Button ID="btnCreateStaff" runat="server" Text="Create Staff Account" CssClass="page-btn button" OnClick="btnCreateStaff_Click" />
                        <asp:Label ID="lblCreateStaffMsg" runat="server" CssClass="result" />
                    </div>
                    <div class="card">
                        <h3>Current Staff</h3>
                        <p class="hint">Read from <code>Staff.xml</code>. Passwords are stored only as salted hashes and are never shown.</p>
                        <asp:Literal ID="litStaffList" runat="server" />
                    </div>
                </div>
            </div>

        </div>
    </form>

    <script>
        // ---------- Tabs: show one panel at a time and remember the choice in the hidden field ----------
        var activeTabField = document.getElementById('<%= ActiveTab.ClientID %>');

        function showTab(id) {
            if (!document.getElementById(id)) id = 'tab-view';
            document.querySelectorAll('.tab-panel').forEach(function (p) {
                p.classList.toggle('active', p.id === id);
            });
            document.querySelectorAll('.tab-btn').forEach(function (b) {
                b.classList.toggle('active', b.getAttribute('data-tab') === id);
            });
            activeTabField.value = id;
        }

        document.querySelectorAll('.tab-btn').forEach(function (b) {
            b.addEventListener('click', function () { showTab(b.getAttribute('data-tab')); });
        });
        showTab(activeTabField.value);

        // ---------- Notes RESTful service (client calls the service with fetch) ----------
        var notesUrl = '<%= ResolveUrl("~/NotesService.ashx") %>';
        var preferredStoreId = '<%= PreferredStoreIdJs %>';

        // Pre-fill note titles with the preferred store, if one is saved in the cookie.
        if (preferredStoreId) {
            document.getElementById('noteTitle').value = 'Store ' + preferredStoreId;
            document.getElementById('searchTitle').value = 'Store ' + preferredStoreId;
        }

        function showNoteResponse(status, body) {
            document.getElementById('noteResult').textContent = 'HTTP ' + status + '\n' + JSON.stringify(body, null, 2);
        }

        async function saveNote() {
            var title = document.getElementById('noteTitle').value;
            var text = document.getElementById('noteText').value;
            if (!title.trim() || !text.trim()) {
                document.getElementById('noteResult').textContent = 'Please enter both a title and note text.';
                return;
            }
            var data = new URLSearchParams();
            data.append('title', title);
            data.append('text', text);
            try {
                var r = await fetch(notesUrl, { method: 'POST', body: data, credentials: 'same-origin' });
                showNoteResponse(r.status, await r.json());
            } catch (err) {
                document.getElementById('noteResult').textContent = 'Error connecting to the Notes service: ' + err;
            }
        }

        async function retrieveNote() {
            var title = document.getElementById('searchTitle').value;
            var found = document.getElementById('noteFound');
            found.textContent = '';
            if (!title.trim()) {
                document.getElementById('noteResult').textContent = 'Please enter a note title.';
                return;
            }
            try {
                var r = await fetch(notesUrl + '?title=' + encodeURIComponent(title), { credentials: 'same-origin' });
                var body = await r.json();
                showNoteResponse(r.status, body);
                // textContent (not innerHTML) so note text can never inject HTML.
                found.textContent = body.success ? body.text : body.message;
                found.className = 'result ' + (body.success ? 'msg-ok' : 'msg-err');
            } catch (err) {
                document.getElementById('noteResult').textContent = 'Error connecting to the Notes service: ' + err;
            }
        }
    </script>
</body>
</html>
