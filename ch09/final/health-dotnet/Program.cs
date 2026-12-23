using Microsoft.AspNetCore.Authentication;
using Microsoft.AspNetCore.Authentication.Cookies;
using Microsoft.AspNetCore.Authentication.OpenIdConnect;
using Microsoft.IdentityModel.Protocols.OpenIdConnect;

var builder = WebApplication.CreateBuilder(args);

builder.Services.AddAuthentication(options =>
{
    options.DefaultScheme = CookieAuthenticationDefaults.AuthenticationScheme;
    options.DefaultChallengeScheme = OpenIdConnectDefaults.AuthenticationScheme;
})
.AddCookie(options =>
{
    options.Events.OnRedirectToAccessDenied = context =>
    {
        context.Response.StatusCode = 403;
        return Task.CompletedTask;
    };
})
.AddOpenIdConnect(options =>
{
    options.Authority = builder.Configuration["Keycloak:Authority"];
    options.ClientId = builder.Configuration["Keycloak:ClientId"];
    options.ClientSecret = builder.Configuration["Keycloak:ClientSecret"];
    options.ResponseType = OpenIdConnectResponseType.Code;
    options.SaveTokens = true;
    options.GetClaimsFromUserInfoEndpoint = true;
    options.RequireHttpsMetadata = false;
    options.Scope.Add("openid");
    options.Scope.Add("profile");
    options.PushedAuthorizationBehavior = PushedAuthorizationBehavior.Disable;
    options.MapInboundClaims = false;
    options.TokenValidationParameters.NameClaimType = "name";
    options.BackchannelHttpHandler = new HttpClientHandler
    {
        ServerCertificateCustomValidationCallback = HttpClientHandler.DangerousAcceptAnyServerCertificateValidator
    };
    options.Events.OnRedirectToIdentityProviderForSignOut = async context =>
    {
        var idToken = await context.HttpContext.GetTokenAsync("id_token");
        if (idToken != null)
            context.ProtocolMessage.IdTokenHint = idToken;
    };
});

builder.Services.AddTransient<IClaimsTransformation, KeycloakClaimsTransformation>();
builder.Services.AddAuthorizationBuilder()
    .AddPolicy("clinical-staff", policy =>
        policy.RequireAssertion(ctx =>
            ctx.User.HasClaim("groups", "/mediterranean/health/doctors") ||
            ctx.User.HasClaim("groups", "/mediterranean/health/nurses")))
    .AddPolicy("doctors", policy =>
        policy.RequireClaim("groups", "/mediterranean/health/doctors"))
    .AddPolicy("admin-staff", policy =>
        policy.RequireClaim("groups", "/mediterranean/health/admin-staff"));

var app = builder.Build();

app.UseStaticFiles();
app.UseAuthentication();
app.UseAuthorization();

app.MapGet("/", () => Results.Redirect("/index.html")).AllowAnonymous();

app.MapGet("/login", () =>
    Results.Challenge(new AuthenticationProperties { RedirectUri = "/" }));

app.MapGet("/logout", async (HttpContext ctx) =>
{
    await ctx.SignOutAsync(CookieAuthenticationDefaults.AuthenticationScheme);
    await ctx.SignOutAsync(OpenIdConnectDefaults.AuthenticationScheme);
});

app.MapGet("/api/userinfo", (HttpContext ctx) =>
{
    if (ctx.User.Identity?.IsAuthenticated != true)
        return Results.Unauthorized();

    object parseValue(string val)
    {
        if (val.StartsWith('{') || val.StartsWith('['))
        {
            try { return System.Text.Json.JsonSerializer.Deserialize<System.Text.Json.JsonElement>(val); }
            catch { return val; }
        }
        return val;
    }

    var claims = ctx.User.Claims
        .GroupBy(c => c.Type)
        .ToDictionary(
            g => g.Key,
            g => g.Count() == 1
                ? parseValue(g.First().Value)
                : (object)g.Select(c => c.Value).ToArray());
    return Results.Ok(claims);
}).RequireAuthorization();

app.MapGet("/dashboard", (HttpContext ctx) =>
{
    if (ctx.User.Identity?.IsAuthenticated != true)
        return Results.Ok(new { authenticated = false });
    var name = ctx.User.Identity?.Name ?? "Unknown";
    return Results.Ok(new { authenticated = true, message = $"Welcome, {name}", section = "Dashboard" });
});

app.MapGet("/appointments", (HttpContext ctx) =>
{
    return Results.Ok(new { section = "Appointments", data = new[]
    {
        new { Id = "APT-001", Patient = "Elena Rossi", Time = "09:00", Status = "Confirmed" },
        new { Id = "APT-002", Patient = "Marco Ferretti", Time = "10:30", Status = "Pending" },
        new { Id = "APT-003", Patient = "Isabelle Dumont", Time = "14:00", Status = "Confirmed" }
    }});
}).RequireAuthorization("clinical-staff");

app.MapGet("/medical-records", (HttpContext ctx) =>
{
    return Results.Ok(new { section = "Medical Records", data = new[]
    {
        new { Id = "MR-2024-001", Patient = "Elena Rossi", Type = "Lab Results", Date = "2024-11-15" },
        new { Id = "MR-2024-002", Patient = "Marco Ferretti", Type = "Imaging", Date = "2024-11-18" }
    }});
}).RequireAuthorization("doctors");

app.MapGet("/staff-schedules", (HttpContext ctx) =>
{
    return Results.Ok(new { section = "Staff Schedules", data = new[]
    {
        new { Name = "Dr. Moreau", Shift = "Morning", Department = "Cardiology" },
        new { Name = "Nurse Ferrara", Shift = "Night", Department = "Emergency" }
    }});
}).RequireAuthorization("admin-staff");

app.Run();
