using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Web;
using System.Web.Security;
using System.Web.UI.WebControls;
using Staff.Components;
using Staff.InventoryManagementService;
using TinaComponents;

namespace Staff
{
    /// <summary>
    /// Staff page (Page2). Only authenticated users whose identity ends in "|Staff" may use it.
    /// Integrates:
    ///   - Inventory Management SOAP service (Noah)      -> View / Manage Inventory tabs
    ///   - Notes RESTful service (Christina)             -> Store Notes tab (called from JavaScript)
    ///   - Preferred-store cookie (Christina)            -> Preferred Store tab, pre-fills store IDs
    ///   - Global.asax visit counter (Christina)         -> shown in the page introduction
    ///   - PasswordHashLibrary DLL (Aryan)               -> hashes new staff passwords for Staff.xml
    /// </summary>
    public partial class StaffPage : System.Web.UI.Page
    {
        // Products below this quantity are highlighted in the inventory tables.
        private const int LowStockHighlight = 10;

        /// <summary>Preferred store ID, escaped for use inside a JavaScript string in the .aspx.</summary>
        protected string PreferredStoreIdJs { get; private set; } = "";

        protected void Page_Load(object sender, EventArgs e)
        {
            // ----- Authorization: only staff may see this page -----
            // Web.config already sends anonymous users to the login page; this check sends
            // logged-in members (identity "name|Member") back to the Default page.
            string identity = Context.User.Identity.Name ?? "";
            if (!Context.User.Identity.IsAuthenticated || !identity.EndsWith("|Staff", StringComparison.Ordinal))
            {
                Response.Redirect("../Page0/Default.aspx?unauthorized=true", false);
                Context.ApplicationInstance.CompleteRequest();
                return;
            }

            lblUsername.Text = Server.HtmlEncode(identity.Substring(0, identity.Length - "|Staff".Length));

            // ----- Global.asax: application-wide visit counter set up in Application_Start/Session_Start -----
            Application.Lock();
            object visits = Application["VisitCount"];
            Application.UnLock();
            lblVisits.Text = visits == null ? "0" : visits.ToString();

            // ----- Cookie: read the preferred store -----
            string storeId, storeName;
            bool hasStore = StoreCookie.TryGetStore(out storeId, out storeName);
            lblPreferredStore.Text = hasStore
                ? Server.HtmlEncode(storeId + " (" + storeName + ")")
                : "none saved";
            PreferredStoreIdJs = hasStore ? HttpUtility.JavaScriptStringEncode(storeId) : "";

            if (!IsPostBack)
            {
                // Pre-fill every Store ID box with the preferred store so staff don't retype it.
                if (hasStore)
                {
                    foreach (TextBox box in new[] { txtViewStoreId, txtProdStoreId, txtLowStoreId,
                                                    txtAddProdStore, txtQtyStore, txtRemProdStore })
                    {
                        box.Text = storeId;
                    }
                    txtPrefStoreId.Text = storeId;
                    txtPrefStoreName.Text = storeName;
                }

                LoadStaffList();
            }
        }

        // =====================================================================
        // Helpers
        // =====================================================================

        /// <summary>
        /// Calls the Inventory Management service and always closes (or aborts) the proxy.
        /// Returns false and shows an error in <paramref name="errorLabel"/> if the service can't be reached.
        /// </summary>
        private bool TryCallInventory<T>(Func<InventoryManagementSoapClient, T> call, Label errorLabel, out T result)
        {
            InventoryManagementSoapClient client = new InventoryManagementSoapClient();
            try
            {
                result = call(client);
                client.Close();
                return true;
            }
            catch (Exception)
            {
                client.Abort();
                ShowMessage(errorLabel, "Could not reach the Inventory Management service. Please try again later.", false);
                result = default(T);
                return false;
            }
        }

        /// <summary>Calls a service method that returns a message string and displays it.</summary>
        private void CallAndShow(Func<InventoryManagementSoapClient, string> call, Label label)
        {
            string message;
            if (TryCallInventory(call, label, out message))
                ShowMessage(label, message ?? "No response from the service.", !LooksLikeError(message));
        }

        /// <summary>Shows a green (success) or red (error) message. Text is HTML-encoded.</summary>
        private void ShowMessage(Label label, string text, bool success)
        {
            label.Text = Server.HtmlEncode(text);
            label.CssClass = "result " + (success ? "msg-ok" : "msg-err");
        }

        /// <summary>Service methods return plain sentences; treat ones starting with these words as errors.</summary>
        private static bool LooksLikeError(string message)
        {
            if (string.IsNullOrEmpty(message)) return true;
            string m = message.ToLowerInvariant();
            return m.StartsWith("no ") || m.StartsWith("cannot") || m.StartsWith("a store with")
                || m.StartsWith("a product with") || m.Contains("must be") || m.Contains("already exists")
                || m.Contains("does not exist") || m.Contains("doesn't exist");
        }

        /// <summary>Reads a required, trimmed text value. Shows an error and returns null if empty.</summary>
        private string Required(TextBox box, string fieldName, Label errorLabel)
        {
            string value = box.Text.Trim();
            if (value == "")
            {
                ShowMessage(errorLabel, fieldName + " is required.", false);
                return null;
            }
            return value;
        }

        /// <summary>Reads a whole number. Shows an error and returns null if invalid or below the minimum.</summary>
        private int? ReadInt(TextBox box, string fieldName, int min, Label errorLabel)
        {
            int value;
            if (!int.TryParse(box.Text.Trim(), out value) || value < min)
            {
                ShowMessage(errorLabel, fieldName + " must be a whole number of at least " + min + ".", false);
                return null;
            }
            return value;
        }

        /// <summary>Builds an HTML table of products. All values are HTML-encoded.</summary>
        private string ProductTable(IEnumerable<Product> products)
        {
            List<Product> list = (products ?? Enumerable.Empty<Product>()).ToList();
            if (list.Count == 0)
                return "<p><em>No products.</em></p>";

            StringBuilder html = new StringBuilder();
            html.Append("<table class=\"data\"><tr><th>Product ID</th><th>Name</th><th>Quantity</th></tr>");
            foreach (Product p in list.OrderBy(p => p.Name))
            {
                html.Append("<tr><td>").Append(HttpUtility.HtmlEncode(p.ProductId))
                    .Append("</td><td>").Append(HttpUtility.HtmlEncode(p.Name))
                    .Append("</td><td").Append(p.Quantity < LowStockHighlight ? " class=\"low\"" : "").Append(">")
                    .Append(p.Quantity).Append("</td></tr>");
            }
            html.Append("</table>");
            return html.ToString();
        }

        /// <summary>Builds the heading and product table for one store.</summary>
        private string StoreBlock(Store store)
        {
            int count = store.Stock == null ? 0 : store.Stock.Length;
            int units = store.Stock == null ? 0 : store.Stock.Sum(p => p.Quantity);
            return "<h4>Store " + HttpUtility.HtmlEncode(store.StoreId) + " &ndash; " + count
                + " product(s), " + units + " unit(s)</h4>" + ProductTable(store.Stock);
        }

        // =====================================================================
        // View Inventory tab (read operations)
        // =====================================================================

        protected void btnGetInventory_Click(object sender, EventArgs e)
        {
            litInventory.Text = "";
            Inventory inventory;
            if (!TryCallInventory(c => c.getInventory(), lblInventoryMsg, out inventory)) return;

            Store[] stores = (inventory == null ? null : inventory.Stores) ?? new Store[0];
            if (stores.Length == 0)
            {
                ShowMessage(lblInventoryMsg, "There are no stores in the system yet.", false);
                return;
            }

            ShowMessage(lblInventoryMsg, stores.Length + " store(s) loaded.", true);
            litInventory.Text = string.Concat(stores.OrderBy(s => s.StoreId).Select(StoreBlock));
        }

        protected void btnGetStore_Click(object sender, EventArgs e)
        {
            litStore.Text = "";
            string storeId = Required(txtViewStoreId, "Store ID", lblStoreMsg);
            if (storeId == null) return;

            Store store;
            if (!TryCallInventory(c => c.getStore(storeId), lblStoreMsg, out store)) return;

            if (store == null)
            {
                ShowMessage(lblStoreMsg, "No store with ID " + storeId + " exists.", false);
                return;
            }
            lblStoreMsg.Text = "";
            litStore.Text = StoreBlock(store);
        }

        protected void btnGetProduct_Click(object sender, EventArgs e)
        {
            string storeId = Required(txtProdStoreId, "Store ID", lblProductMsg);
            if (storeId == null) return;
            string name = Required(txtProdName, "Product name", lblProductMsg);
            if (name == null) return;

            Product product;
            if (!TryCallInventory(c => c.getProduct(storeId, name), lblProductMsg, out product)) return;

            if (product == null)
            {
                ShowMessage(lblProductMsg, "No product named '" + name + "' was found in store " + storeId + ".", false);
                return;
            }
            ShowMessage(lblProductMsg, product.Name + " (ID " + product.ProductId + "): " + product.Quantity
                + " unit(s) in store " + storeId + ".", true);
        }

        protected void btnLowStock_Click(object sender, EventArgs e)
        {
            litLowStock.Text = "";
            string storeId = Required(txtLowStoreId, "Store ID", lblLowMsg);
            if (storeId == null) return;
            int? threshold = ReadInt(txtThreshold, "Threshold", 1, lblLowMsg);
            if (threshold == null) return;

            int limit = threshold.Value;
            Product[] low;
            if (!TryCallInventory(c => c.lowStock(storeId, limit), lblLowMsg, out low)) return;

            // The service returns null when the store does not exist.
            if (low == null)
            {
                ShowMessage(lblLowMsg, "No store with ID " + storeId + " exists.", false);
                return;
            }
            if (low.Length == 0)
            {
                ShowMessage(lblLowMsg, "Good news: no products in store " + storeId + " are below " + threshold + ".", true);
                return;
            }
            ShowMessage(lblLowMsg, low.Length + " product(s) below " + threshold + ":", false);
            litLowStock.Text = ProductTable(low);
        }

        // =====================================================================
        // Manage Inventory tab (create / update / delete operations)
        // =====================================================================

        protected void btnAddStore_Click(object sender, EventArgs e)
        {
            string storeId = Required(txtAddStoreId, "Store ID", lblAddStoreMsg);
            if (storeId == null) return;
            CallAndShow(c => c.addStore(storeId), lblAddStoreMsg);
        }

        protected void btnAddProduct_Click(object sender, EventArgs e)
        {
            string storeId = Required(txtAddProdStore, "Store ID", lblAddProductMsg);
            if (storeId == null) return;
            string productId = Required(txtAddProdId, "Product ID", lblAddProductMsg);
            if (productId == null) return;
            string name = Required(txtAddProdName, "Product name", lblAddProductMsg);
            if (name == null) return;

            // An empty quantity means 0, like the service's default.
            if (txtAddProdQty.Text.Trim() == "") txtAddProdQty.Text = "0";
            int? qty = ReadInt(txtAddProdQty, "Starting quantity", 0, lblAddProductMsg);
            if (qty == null) return;

            int quantity = qty.Value;
            CallAndShow(c => c.addProduct(storeId, productId, name, quantity), lblAddProductMsg);
        }

        /// <summary>Shared input handling for the Restock and Sell buttons.</summary>
        private void ChangeQuantity(bool restock)
        {
            string storeId = Required(txtQtyStore, "Store ID", lblQtyMsg);
            if (storeId == null) return;
            string name = Required(txtQtyProduct, "Product name", lblQtyMsg);
            if (name == null) return;
            int? amount = ReadInt(txtQtyAmount, "Amount", 1, lblQtyMsg);
            if (amount == null) return;

            int units = amount.Value;
            CallAndShow(c => restock
                ? c.restockProduct(storeId, name, units)
                : c.sellProduct(storeId, name, units), lblQtyMsg);
        }

        protected void btnRestock_Click(object sender, EventArgs e) { ChangeQuantity(true); }

        protected void btnSell_Click(object sender, EventArgs e) { ChangeQuantity(false); }

        protected void btnBalance_Click(object sender, EventArgs e)
        {
            string name = Required(txtBalanceProduct, "Product name", lblBalanceMsg);
            if (name == null) return;
            CallAndShow(c => c.balanceProduct(name), lblBalanceMsg);
        }

        protected void btnRemoveProduct_Click(object sender, EventArgs e)
        {
            string storeId = Required(txtRemProdStore, "Store ID", lblRemProdMsg);
            if (storeId == null) return;
            string name = Required(txtRemProdName, "Product name", lblRemProdMsg);
            if (name == null) return;
            CallAndShow(c => c.removeProduct(storeId, name), lblRemProdMsg);
        }

        protected void btnRemoveStore_Click(object sender, EventArgs e)
        {
            string storeId = Required(txtRemStoreId, "Store ID", lblRemStoreMsg);
            if (storeId == null) return;
            CallAndShow(c => c.removeStore(storeId), lblRemStoreMsg);
        }

        // =====================================================================
        // Preferred Store tab (cookie component)
        // =====================================================================

        protected void btnSaveStore_Click(object sender, EventArgs e)
        {
            try
            {
                StoreCookie.SaveStore(txtPrefStoreId.Text, txtPrefStoreName.Text);
                string id = txtPrefStoreId.Text.Trim();
                string name = txtPrefStoreName.Text.Trim();

                // The new cookie is only sent back on the NEXT request, so update this page's display directly.
                lblPreferredStore.Text = Server.HtmlEncode(id + " (" + name + ")");
                PreferredStoreIdJs = HttpUtility.JavaScriptStringEncode(id);
                foreach (TextBox box in new[] { txtViewStoreId, txtProdStoreId, txtLowStoreId,
                                                txtAddProdStore, txtQtyStore, txtRemProdStore })
                {
                    box.Text = id;
                }
                ShowMessage(lblPrefMsg, "Preferred store saved for 30 days.", true);
            }
            catch (ArgumentException ex)
            {
                ShowMessage(lblPrefMsg, ex.Message, false);
            }
        }

        protected void btnClearStore_Click(object sender, EventArgs e)
        {
            StoreCookie.ClearStore();
            lblPreferredStore.Text = "none saved";
            PreferredStoreIdJs = "";
            txtPrefStoreId.Text = "";
            txtPrefStoreName.Text = "";
            ShowMessage(lblPrefMsg, "Preferred store cleared.", true);
        }

        // =====================================================================
        // Staff Accounts tab (Staff.xml + PasswordHashLibrary DLL)
        // =====================================================================

        protected void btnCreateStaff_Click(object sender, EventArgs e)
        {
            try
            {
                string message = StaffAccountManager.AddStaff(
                    txtNewUsername.Text, txtNewEmail.Text, txtNewPassword.Text, txtNewConfirm.Text);
                ShowMessage(lblCreateStaffMsg, message, true);

                // Clear the form after a successful add.
                txtNewUsername.Text = "";
                txtNewEmail.Text = "";
            }
            catch (ArgumentException ex)
            {
                ShowMessage(lblCreateStaffMsg, ex.Message, false);
            }
            catch (Exception)
            {
                ShowMessage(lblCreateStaffMsg, "The staff account could not be saved. Staff.xml may be missing or read-only.", false);
            }

            // Password boxes are never re-filled by ASP.NET, so nothing to clear there.
            LoadStaffList();
        }

        /// <summary>Shows the current staff usernames and emails (never the password hashes).</summary>
        private void LoadStaffList()
        {
            try
            {
                List<StaffAccountManager.StaffInfo> staff = StaffAccountManager.GetStaff();
                if (staff.Count == 0)
                {
                    litStaffList.Text = "<p><em>No staff accounts found.</em></p>";
                    return;
                }

                StringBuilder html = new StringBuilder("<table class=\"data\"><tr><th>Username</th><th>Email</th></tr>");
                foreach (var s in staff)
                {
                    html.Append("<tr><td>").Append(HttpUtility.HtmlEncode(s.Username))
                        .Append("</td><td>").Append(HttpUtility.HtmlEncode(s.Email)).Append("</td></tr>");
                }
                html.Append("</table>");
                litStaffList.Text = html.ToString();
            }
            catch (Exception)
            {
                litStaffList.Text = "<p class=\"msg-err\">Could not read Staff.xml.</p>";
            }
        }

        // =====================================================================
        // Navigation
        // =====================================================================

        protected void DefaultBtn_Click(object sender, EventArgs e)
        {
            Response.Redirect("../Page0/Default.aspx");
        }

        protected void LogoutBtn_Click(object sender, EventArgs e)
        {
            FormsAuthentication.SignOut();
            Session.Abandon();
            Response.Redirect("../Page0/Default.aspx");
        }
    }
}
