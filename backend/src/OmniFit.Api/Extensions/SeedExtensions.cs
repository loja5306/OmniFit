using Microsoft.AspNetCore.Identity;

namespace OmniFit.Api.Extensions
{
    public static class SeedExtensions
    {
        public static async Task SeedAdminAsync(this WebApplication app)
        {
            var email = app.Configuration["SeedAdmin:Email"];
            var password = app.Configuration["SeedAdmin:Password"];
            if (string.IsNullOrEmpty(email) || string.IsNullOrEmpty(password)) return;

            using var scope = app.Services.CreateScope();
            var users = scope.ServiceProvider.GetRequiredService<UserManager<IdentityUser>>();

            var user = await users.FindByEmailAsync(email);
            if (user == null)
            {
                user = new IdentityUser { UserName = email, Email = email };
                ThrowIfFailed(await users.CreateAsync(user, password));
            }

            if (!await users.IsInRoleAsync(user, "Admin"))
            {
                ThrowIfFailed(await users.AddToRoleAsync(user, "Admin"));
            }
        }

        private static void ThrowIfFailed(IdentityResult result)
        {
            if (!result.Succeeded)
            {
                throw new InvalidOperationException(string.Join(", ", result.Errors.Select(e => e.Description)));
            }
        }
    }
}