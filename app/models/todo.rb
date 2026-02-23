class Todo
  include Aws::Record

  set_table_name "Todos"

  string_attr :id, hash_key: true
  string_attr :title
  boolean_attr :completed, default_value: false
  string_attr :created_at

  def self.all_todos
    scan.to_a.sort_by { |t| t.created_at || "" }.reverse
  end

  def self.find(id)
    find_by_id(id)
  end

  def self.find_by_id(id)
    query(
      key_condition_expression: "id = :id",
      expression_attribute_values: { ":id" => id }
    ).first
  end

  def assign_attributes(attrs)
    attrs.each do |key, value|
      public_send(:"#{key}=", value)
    end
  end
end
