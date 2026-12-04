package com.mycompany.insurancerenewalpipeline;

import org.junit.jupiter.api.Test;
import static org.junit.jupiter.api.Assertions.*;

public class ClientModelTest {

    @Test
    public void testClientStatusAndActiveFlag() {
        Client client = new Client();
        client.setClientId(101);
        client.setClientName("Pooja Sharma");
        client.setStatus("ACTIVE");

        assertTrue(client.isActive());
        assertEquals("ACTIVE", client.getStatus());

        // Toggle to INACTIVE
        client.setStatus("INACTIVE");
        assertFalse(client.isActive());
        assertEquals("INACTIVE", client.getStatus());
    }

    @Test
    public void testDefaultStatusIsActive() {
        Client client = new Client();
        assertEquals("ACTIVE", client.getStatus(), "Default client status must be ACTIVE");
        assertTrue(client.isActive());
    }

    @Test
    public void testAllFieldsConstructor() {
        Client c = new Client(1, "Vikram Sen", "1990-01-01", "9820000000", "vikram@example.com",
                "123 Street", "Delhi", "2022-01-01", "Anita Sen", "Spouse", "ACTIVE");
        assertEquals(1, c.getClientId());
        assertEquals("Vikram Sen", c.getClientName());
        assertEquals("9820000000", c.getMobileNo());
        assertTrue(c.isActive());
    }
}
