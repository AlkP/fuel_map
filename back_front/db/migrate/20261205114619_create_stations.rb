class CreateStations < ActiveRecord::Migration[8.1]
  def change
    create_table :stations do |t|
      t.string :azs_id
      t.jsonb :location
      t.string :name
      t.string :address

      t.timestamps
    end

    add_index :stations, :azs_id, unique: true
  end
end
