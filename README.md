# Authkit

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

Opinionated, configurable authentication library for Elixir/Phoenix applications.

## Core Philosophy

`AuthKit` provides a clean and extensible foundation for session-based authentication in Phoenix apps, allowing developers to define their own `User` and `Session` schemas while leveraging a set of pre-built plugs and controllers to handle the most common authentication flows.

The library focuses on **configuration over code duplication**, enabling you to stop copying the same authentication logic across projects and instead focus on what makes your application unique.

## Features

*   **Pluggable Authentication**: Easily mount authentication into your Phoenix router using `AuthKit.Plugs.Session` and `AuthKit.Plugs.RequireUser`.
*   **Configurable Schemas**: Bring your own `User` and `Session` schemas. `AuthKit` works with any Ecto schema that implements the required behaviours.
*   **Session Management**: Provides a default ETS-based session storage for development and testing, with the ability to implement your own (e.g., Redis) using the `AuthKit.SessionStorage` behaviour.
*   **Built-in Controller Macros**: Generate common endpoints like `login`, `logout`, and `register` directly in your controllers with minimal boilerplate.
*   **Cookie-Based Sessions**: Securely stores session tokens in HTTP-only, secure cookies.
*   **Extensible**: Designed to be extended and overridden to fit your specific authentication needs.

## Installation

Add `authkit` to your list of dependencies in `mix.exs`:

```elixir
def deps do
  [
    {:authkit, git: "https://github.com/dvolkow/authkit.git", branch: "master"}
  ]
end
```

## Usage

Auth abilities:

```elixir
# lib/my_app/auth.ex
defmodule MyApp.Auth do
  use AuthKit,
    repo: MyApp.Repo,
    user_schema: MyApp.Users.User,
    session_schema: MyApp.Users.Session
end
```

Auth controller:

```elixir

# lib/my_app_web/controllers/auth_controller.ex
defmodule MyAppWeb.AuthController do
  use MyAppWeb, :controller
  use AuthKit.AuthController,
    app: MyAppWeb,
    auth: MyApp.Auth,
    redirect_to: "/",
    max_age: 24 * 60 * 60, # 1 day
    fallback: &auth_fallback/1

  # Fallback function for invalid credentials
  def auth_fallback(conn) do
    conn
    |> put_status(401)
    |> json(%{error: "Invalid login or password"})
  end
end
```
