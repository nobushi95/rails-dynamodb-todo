namespace :dynamodb do
  desc "Create DynamoDB tables"
  task create_tables: :environment do
    client = Aws::DynamoDB::Client.new

    begin
      client.create_table(
        table_name: "Todos",
        key_schema: [
          { attribute_name: "id", key_type: "HASH" }
        ],
        attribute_definitions: [
          { attribute_name: "id", attribute_type: "S" }
        ],
        billing_mode: "PAY_PER_REQUEST"
      )
      puts "Created table: Todos"
    rescue Aws::DynamoDB::Errors::ResourceInUseException
      puts "Table Todos already exists, skipping."
    end
  end

  desc "Drop DynamoDB tables"
  task drop_tables: :environment do
    client = Aws::DynamoDB::Client.new

    begin
      client.delete_table(table_name: "Todos")
      puts "Deleted table: Todos"
    rescue Aws::DynamoDB::Errors::ResourceNotFoundException
      puts "Table Todos does not exist, skipping."
    end
  end
end
