package com.ecommerce.dao;

import com.ecommerce.model.ShippingAddress;
import com.ecommerce.util.DBConnection;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class ShippingAddressDAO {
    
    // Add shipping address
    public boolean addAddress(ShippingAddress address) {
        String sql = "INSERT INTO shipping_addresses (user_id, full_name, address_line1, " +
                    "address_line2, city, state, postal_code, country, phone_number, is_default) " +
                    "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            
            // If this is default, unset other defaults for this user
            if (address.isDefault()) {
                unsetDefaultAddresses(conn, address.getUserId());
            }
            
            stmt.setInt(1, address.getUserId());
            stmt.setString(2, address.getFullName());
            stmt.setString(3, address.getAddressLine1());
            stmt.setString(4, address.getAddressLine2());
            stmt.setString(5, address.getCity());
            stmt.setString(6, address.getState());
            stmt.setString(7, address.getPostalCode());
            stmt.setString(8, address.getCountry());
            stmt.setString(9, address.getPhoneNumber());
            stmt.setBoolean(10, address.isDefault());
            
            int affectedRows = stmt.executeUpdate();
            
            if (affectedRows > 0) {
                ResultSet rs = stmt.getGeneratedKeys();
                if (rs.next()) {
                    address.setAddressId(rs.getInt(1));
                    return true;
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }
    
    // Get addresses by user
    public List<ShippingAddress> getAddressesByUser(int userId) {
        List<ShippingAddress> addresses = new ArrayList<>();
        String sql = "SELECT * FROM shipping_addresses WHERE user_id = ? ORDER BY is_default DESC";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, userId);
            ResultSet rs = stmt.executeQuery();
            
            while (rs.next()) {
                addresses.add(extractAddressFromResultSet(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return addresses;
    }
    
    // Get default address
    public ShippingAddress getDefaultAddress(int userId) {
        String sql = "SELECT * FROM shipping_addresses WHERE user_id = ? AND is_default = TRUE";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, userId);
            ResultSet rs = stmt.executeQuery();
            
            if (rs.next()) {
                return extractAddressFromResultSet(rs);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }
    
    // Update address
    public boolean updateAddress(ShippingAddress address) {
        String sql = "UPDATE shipping_addresses SET full_name = ?, address_line1 = ?, " +
                    "address_line2 = ?, city = ?, state = ?, postal_code = ?, country = ?, " +
                    "phone_number = ?, is_default = ? WHERE address_id = ? AND user_id = ?";
        
        try (Connection conn = DBConnection.getConnection()) {
            // If this is default, unset other defaults for this user
            if (address.isDefault()) {
                unsetDefaultAddresses(conn, address.getUserId());
            }
            
            try (PreparedStatement stmt = conn.prepareStatement(sql)) {
                stmt.setString(1, address.getFullName());
                stmt.setString(2, address.getAddressLine1());
                stmt.setString(3, address.getAddressLine2());
                stmt.setString(4, address.getCity());
                stmt.setString(5, address.getState());
                stmt.setString(6, address.getPostalCode());
                stmt.setString(7, address.getCountry());
                stmt.setString(8, address.getPhoneNumber());
                stmt.setBoolean(9, address.isDefault());
                stmt.setInt(10, address.getAddressId());
                stmt.setInt(11, address.getUserId());
                
                return stmt.executeUpdate() > 0;
            }
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
    
    // Delete address
    public boolean deleteAddress(int addressId, int userId) {
        String sql = "DELETE FROM shipping_addresses WHERE address_id = ? AND user_id = ?";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, addressId);
            stmt.setInt(2, userId);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
    
    private void unsetDefaultAddresses(Connection conn, int userId) throws SQLException {
        String sql = "UPDATE shipping_addresses SET is_default = FALSE WHERE user_id = ?";
        
        try (PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, userId);
            stmt.executeUpdate();
        }
    }
    
    private ShippingAddress extractAddressFromResultSet(ResultSet rs) throws SQLException {
        ShippingAddress address = new ShippingAddress();
        address.setAddressId(rs.getInt("address_id"));
        address.setUserId(rs.getInt("user_id"));
        address.setFullName(rs.getString("full_name"));
        address.setAddressLine1(rs.getString("address_line1"));
        address.setAddressLine2(rs.getString("address_line2"));
        address.setCity(rs.getString("city"));
        address.setState(rs.getString("state"));
        address.setPostalCode(rs.getString("postal_code"));
        address.setCountry(rs.getString("country"));
        address.setPhoneNumber(rs.getString("phone_number"));
        address.setDefault(rs.getBoolean("is_default"));
        return address;
    }
}