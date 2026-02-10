# JWT Authentication Implementation

This application uses a pure Ruby JWT implementation without any external gems. The JWT tokens are stored in HTTP-only cookies for security.

## How It Works

1. **JWT Service** (`app/services/jwt_service.rb`)
   - Encodes user data into JWT tokens using HMAC-SHA256
   - Decodes and verifies JWT tokens
   - Uses Base64 URL-safe encoding (standard JWT format)
   - Implements constant-time comparison to prevent timing attacks

2. **Authentication Concern** (`app/controllers/concerns/authenticable.rb`)
   - Provides `current_user` helper method
   - Provides `signed_in?` helper method
   - Manages JWT token cookies
   - Provides `require_authentication` before_action for protected routes

## Configuration

The JWT secret key is determined in this order:
1. `Rails.application.credentials.dig(:jwt, :secret_key)` (recommended for production)
2. `ENV["JWT_SECRET_KEY"]` environment variable
3. `Rails.application.secret_key_base` (fallback)

To set a custom JWT secret in production:
```bash
# In config/credentials.yml.enc (edit with: rails credentials:edit)
jwt:
  secret_key: your-secret-key-here
```

Or set an environment variable:
```bash
JWT_SECRET_KEY=your-secret-key-here
```

## Usage

### Sign In
```ruby
# POST /sign_in
# Sets JWT token in HTTP-only cookie
# Redirects to root_path on success
```

### Sign Up
```ruby
# POST /sign_up
# Creates user account and sets JWT token
# Redirects to root_path on success
```

### Sign Out
```ruby
# DELETE /sign_out
# Clears JWT token cookie
# Redirects to root_path
```

### Protected Routes
To require authentication for a controller action:

```ruby
class ProtectedController < ApplicationController
  before_action :require_authentication
  
  def index
    # Only accessible to signed-in users
    @user = current_user
  end
end
```

### Access Current User
In controllers and views:
```ruby
current_user  # Returns User object or nil
signed_in?    # Returns true if user is signed in
```

## Token Structure

JWT tokens contain:
- `user_id`: The user's database ID
- `email`: The user's email address
- `iat`: Issued at timestamp
- `exp`: Expiration timestamp (7 days from creation)

## Security Features

1. **HTTP-only cookies**: Prevents JavaScript access to tokens (XSS protection)
2. **Secure flag**: Enabled in production (HTTPS only)
3. **SameSite: Lax**: CSRF protection
4. **Token expiration**: Tokens expire after 7 days
5. **Signature verification**: HMAC-SHA256 signature prevents tampering
6. **Constant-time comparison**: Prevents timing attacks

## Token Expiration

Tokens expire 7 days after creation. Users will need to sign in again after expiration.

To change the expiration time, modify the `expires_in` parameter in:
- `app/controllers/concerns/authenticable.rb` → `set_jwt_token` method
- `app/services/jwt_service.rb` → `encode` method default parameter
