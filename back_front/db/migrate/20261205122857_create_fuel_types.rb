class CreateFuelTypes < ActiveRecord::Migration[8.1]
  def change
    create_table :fuel_types do |t|
      t.string :code
      t.string :name

      t.timestamps
    end

    add_index :fuel_types, :code, unique: true
  end
end
