using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Text.RegularExpressions;
using System.Web;
using System.Xml.Linq;
using PasswordHashLibrary;

namespace Staff.Components
{
    /// <summary>
    /// Reads and adds staff accounts in Staff.xml.
    ///
    /// Staff.xml belongs to the Default/Login application (Page0), because that is where
    /// Login.aspx checks staff credentials. The staff page is a separate application (Page2),
    /// so it reaches the file through the sibling folder. The XML format is the same one
    /// Login.aspx / UserManager reads:
    ///   &lt;ArrayOfUser&gt;&lt;User&gt;&lt;Username/&gt;&lt;Email/&gt;&lt;Password/&gt;&lt;/User&gt;&lt;/ArrayOfUser&gt;
    /// </summary>
    public static class StaffAccountManager
    {
        // Only one thread may read-modify-write the XML file at a time.
        private static readonly object FileLock = new object();

        // Username: 2-30 letters (2 so the required "TA" account fits), digits, '.', '_' or '-'. The '|' character is not allowed
        // because the login identity is stored as "username|Staff".
        private static readonly Regex UsernamePattern = new Regex(@"^[A-Za-z0-9._-]{2,30}$");
        private static readonly Regex EmailPattern = new Regex(@"^[^@\s]+@[^@\s]+\.[^@\s]+$");

        /// <summary>A staff account as shown on the page (never includes the password hash).</summary>
        public class StaffInfo
        {
            public string Username { get; set; }
            public string Email { get; set; }
        }

        /// <summary>
        /// Finds Staff.xml. On WebStrar the Default application is deployed to Page0;
        /// when run from Visual Studio the project folder is called DefaultPage.
        /// </summary>
        /// <returns>The full path to Staff.xml, or null if it cannot be found.</returns>
        public static string GetStaffXmlPath()
        {
            string appRoot = HttpContext.Current.Server.MapPath("~");
            string[] candidates =
            {
                Path.Combine(appRoot, "..", "Page0", "App_Data", "Staff.xml"),
                Path.Combine(appRoot, "..", "DefaultPage", "App_Data", "Staff.xml")
            };

            foreach (string candidate in candidates)
            {
                string full = Path.GetFullPath(candidate);
                if (File.Exists(full))
                    return full;
            }
            return null;
        }

        /// <summary>Returns the username and email of every staff account.</summary>
        public static List<StaffInfo> GetStaff()
        {
            string path = GetStaffXmlPath();
            if (path == null)
                throw new FileNotFoundException("Staff.xml could not be found.");

            lock (FileLock)
            {
                XDocument doc = XDocument.Load(path);
                return doc.Root.Elements("User")
                    .Select(u => new StaffInfo
                    {
                        Username = (string)u.Element("Username") ?? "",
                        Email = (string)u.Element("Email") ?? ""
                    })
                    .ToList();
            }
        }

        /// <summary>
        /// Checks the password rules: 7+ characters (7 so the required TA password "Cse445!" fits) with an uppercase letter,
        /// a lowercase letter, a digit and a special character.
        /// </summary>
        public static bool IsStrongPassword(string password)
        {
            return password != null
                && password.Length >= 7
                && password.Any(char.IsUpper)
                && password.Any(char.IsLower)
                && password.Any(char.IsDigit)
                && password.Any(c => !char.IsLetterOrDigit(c));
        }

        /// <summary>
        /// Validates the input, hashes the password with the team's PasswordHashLibrary DLL,
        /// and appends the new account to Staff.xml.
        /// Inputs: username, email, password, confirmPassword.
        /// Output: a success message. Throws ArgumentException with a user-friendly message on bad input.
        /// </summary>
        public static string AddStaff(string username, string email, string password, string confirmPassword)
        {
            username = (username ?? "").Trim();
            email = (email ?? "").Trim();

            // ----- Validate input -----
            if (username == "" || email == "" || string.IsNullOrEmpty(password) || string.IsNullOrEmpty(confirmPassword))
                throw new ArgumentException("Please fill in all fields.");

            if (!UsernamePattern.IsMatch(username))
                throw new ArgumentException("Username must be 2-30 characters using only letters, numbers, '.', '_' or '-'.");

            if (email.Length > 100 || !EmailPattern.IsMatch(email))
                throw new ArgumentException("Please enter a valid email address.");

            if (password != confirmPassword)
                throw new ArgumentException("Passwords do not match.");

            if (!IsStrongPassword(password))
                throw new ArgumentException("Password must be at least 7 characters and include an uppercase letter, a lowercase letter, a number and a special character.");

            string path = GetStaffXmlPath();
            if (path == null)
                throw new FileNotFoundException("Staff.xml could not be found.");

            lock (FileLock)
            {
                XDocument doc = XDocument.Load(path);

                // ----- Usernames and emails must be unique (case-insensitive, like Login.aspx) -----
                foreach (XElement user in doc.Root.Elements("User"))
                {
                    if (string.Equals((string)user.Element("Username"), username, StringComparison.OrdinalIgnoreCase))
                        throw new ArgumentException("A staff member with that username already exists.");
                    if (string.Equals((string)user.Element("Email"), email, StringComparison.OrdinalIgnoreCase))
                        throw new ArgumentException("A staff member with that email already exists.");
                }

                // ----- Hash locally with our DLL; the plain-text password is never stored -----
                string hashed = PasswordHasher.HashPassword(password);

                doc.Root.Add(new XElement("User",
                    new XElement("Username", username),
                    new XElement("Email", email),
                    new XElement("Password", hashed)));

                doc.Save(path);
            }

            return "Staff account '" + username + "' was created. They can now log in on the Staff login page.";
        }
    }
}
