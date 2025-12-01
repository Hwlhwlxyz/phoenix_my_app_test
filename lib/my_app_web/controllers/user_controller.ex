defmodule MyAppWeb.UserController do
  use MyAppWeb, :controller
  use PhoenixSwagger
  alias MyApp.Users
  alias MyApp.Users.User

  action_fallback MyAppWeb.FallbackController
def swagger_definitions do
  %{
    User: swagger_schema do
      title "User"
      description "A user of the application"
      properties do
        name :string, "Users name", required: true
        id :string, "Unique identifier", required: true
        note :string, "note"
      end
      example %{
        name: "Joe",
        note: "here is note"
      }
    end,
    Users: swagger_schema do
      title "Users"
      description "A collection of Users"
      type :array
      items Schema.ref(:User)
    end,
    UserInput: swagger_schema do
      title "UserInput"
      description "UserInput"
      properties do
        user(Schema.ref(:User), "User details")
      end
      example %{
        user: %{
          name: "Joe",
          note: "Here is a note"
        }
      }
    end
  }
end

  swagger_path :index do
    get("/users")
    summary("Query for users")
    description("Query for users with optional paging and filtering.")
    produces("application/json")
    tag("Users")
    operation_id("list_users")
    paging

    response(200, "OK", Schema.ref(:UserList))
    response(400, "Client Error")
  end

  def index(conn, _params) do
    users = Users.list_users()
    render(conn, :index, users: users)
  end

  swagger_path :create do
    post("/users")
    summary("Create a new user")
    description("Create a new user with `name` and `note` fields.")
    consumes("application/json")
    produces("application/json")
    tag("Users")
    operation_id("create_user")

    parameters do
      user(:body, Schema.ref(:UserInput), "User object to be created", required: true)
    end

    response(201, "Created", Schema.ref(:User))
    response(400, "Bad Request")
    response(422, "Unprocessable Entity")
  end

  def create(conn, %{"user" => user_params}) do
    with {:ok, %User{} = user} <- Users.create_user(user_params) do
      conn
      |> put_status(:created)
      |> put_resp_header("location", ~p"/users/#{user}")
      |> render(:show, user: user)
    end
  end

  swagger_path :show do
    get("/users/{id}")
    summary("Get a user by ID")
    description("Retrieve a user by their ID.")
    produces("application/json")
    tag("Users")
    operation_id("get_user")

    parameters do
      id(:path, :string, "User ID", required: true)
    end

    response(200, "OK", Schema.ref(:User))
    response(404, "Not Found")
  end

  def show(conn, %{"id" => id}) do
    user = Users.get_user!(id)
    render(conn, :show, user: user)
  end

  swagger_path :update do
    put("/users/{id}")
    summary("Update a user")
    description("Update an existing user's information.")
    consumes("application/json")
    produces("application/json")
    tag("Users")
    operation_id("update_user")

    parameters do
      id(:path, :string, "User ID", required: true)
      user(:body, Schema.ref(:UserInput), "Updated user information", required: true)
    end

    response(200, "OK", Schema.ref(:User))
    response(400, "Bad Request")
    response(404, "Not Found")
    response(422, "Unprocessable Entity")
  end

  def update(conn, %{"id" => id, "user" => user_params}) do
    user = Users.get_user!(id)

    with {:ok, %User{} = user} <- Users.update_user(user, user_params) do
      render(conn, :show, user: user)
    end
  end

  swagger_path :delete do
    PhoenixSwagger.Path.delete("/users/{id}")
    summary("Delete a user")
    description("Delete a user by their ID.")
    produces("application/json")
    tag("Users")
    operation_id("delete_user")

    parameters do
      id(:path, :string, "User ID", required: true)
    end

    response(204, "No Content")
    response(404, "Not Found")
  end

  def delete(conn, %{"id" => id}) do
    user = Users.get_user!(id)

    with {:ok, %User{}} <- Users.delete_user(user) do
      send_resp(conn, :no_content, "")
    end
  end
end
