
using System;
using System.IO;
using System.Net;
using System.Text;
using System.Web.Script.Serialization;
using System.Web.Security;

namespace Member
{
    public partial class MemberPage : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            // Allow only authenticated members.
            string identity = Context.User.Identity.Name ?? "";

            if (!Context.User.Identity.IsAuthenticated ||
                !identity.EndsWith("|Member", StringComparison.Ordinal))
            {
                Response.Redirect("../Page0/Default.aspx?unauthorized=true");
                return;
            }

            if (!IsPostBack)
            {
                // Display the logged-in username.
                string[] parts = identity.Split('|');
                lblUsername.Text = Server.HtmlEncode(parts[0]);
            }
        }

        // Download website content using the WCF service.
        protected void btnDownload_Click(object sender, EventArgs e)
        {
            lblDownloadResult.Text = "";
            lblFilteredResult.Text = "";

            string url = txtWebsiteUrl.Text.Trim();

            if (string.IsNullOrWhiteSpace(url))
            {
                lblDownloadResult.Text = "Please enter a website URL.";
                return;
            }

            Uri websiteUri;

            if (!Uri.TryCreate(url, UriKind.Absolute, out websiteUri) ||
                (websiteUri.Scheme != Uri.UriSchemeHttp &&
                 websiteUri.Scheme != Uri.UriSchemeHttps))
            {
                lblDownloadResult.Text =
                    "Please enter a valid HTTP or HTTPS URL.";
                return;
            }

            WebDownloadRef.Service1Client client = null;

            try
            {
                // Call the Assignment 3 WebDownloading service.
                client = new WebDownloadRef.Service1Client();

                string content = client.WebDownload(url);

                client.Close();

                if (content == null ||
                    content.StartsWith("Error:", StringComparison.OrdinalIgnoreCase))
                {
                    txtContent.Text = "";
                    lblDownloadResult.Text =
                        Server.HtmlEncode(content ?? "No content received.");
                    return;
                }

                // Show downloaded HTML in the content textbox.
                txtContent.Text = content;

                lblDownloadResult.Text =
                    "Website content downloaded successfully.";
            }
            catch (Exception)
            {
                if (client != null)
                {
                    client.Abort();
                }

                lblDownloadResult.Text =
                    "Unable to download the website. Check the URL and service connection.";
            }
        }

        // Filter content using the Assignment 5 REST service.
        protected void btnFilter_Click(object sender, EventArgs e)
        {
            lblFilteredResult.Text = "";

            string input = txtContent.Text;

            if (string.IsNullOrWhiteSpace(input))
            {
                lblFilteredResult.Text =
                    "Please enter or download website content first.";
                return;
            }

            string url =
                "https://webstrarportal.fulton.asu.edu/sites/website59/Page8/Service1.svc/filter";

            try
            {
                JavaScriptSerializer serializer =
                    new JavaScriptSerializer();

                string jsonInput = serializer.Serialize(input);
                byte[] data = Encoding.UTF8.GetBytes(jsonInput);

                HttpWebRequest request =
                    (HttpWebRequest)WebRequest.Create(url);

                request.Method = "POST";
                request.ContentType = "application/json";
                request.Accept = "application/json";
                request.ContentLength = data.Length;
                request.Timeout = 15000;

                using (Stream stream = request.GetRequestStream())
                {
                    stream.Write(data, 0, data.Length);
                }

                using (WebResponse response = request.GetResponse())
                using (StreamReader reader =
                    new StreamReader(response.GetResponseStream()))
                {
                    string jsonResult = reader.ReadToEnd();

                    string result =
                        serializer.Deserialize<string>(jsonResult);

                    lblFilteredResult.Text =
                        Server.HtmlEncode(result);
                }
            }
            catch (WebException)
            {
                lblFilteredResult.Text =
                    "Unable to connect to WordFilter service.";
            }
            catch (Exception)
            {
                lblFilteredResult.Text =
                    "An error occurred while filtering the text.";
            }
        }

        // Navigate back to the default page.
        protected void DefaultBtn_Click(object sender, EventArgs e)
        {
            Response.Redirect("../Page0/Default.aspx");
        }

        // Log out of the application.
        protected void LogoutBtn_Click(object sender, EventArgs e)
        {
            FormsAuthentication.SignOut();
            Response.Redirect("../Page0/Default.aspx");
        }
    }
}
