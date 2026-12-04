package com.mycompany.insurancerenewalpipeline;

import org.junit.jupiter.api.Test;
import static org.junit.jupiter.api.Assertions.*;

public class PaymentModelTest {

    @Test
    public void testPaymentVoidAndReversedChecks() {
        Payment p = new Payment();
        p.setPaymentId(10);
        p.setPaymentAmount(5000.0);
        p.setPaymentStatus("COMPLETED");

        assertFalse(p.isVoidOrReversed());

        p.setPaymentStatus("VOID");
        assertTrue(p.isVoidOrReversed());

        p.setPaymentStatus("REVERSED");
        assertTrue(p.isVoidOrReversed());
    }

    @Test
    public void testTransactionReference() {
        Payment p = new Payment();
        p.setTransactionRef("TXN-20261104-001");
        assertEquals("TXN-20261104-001", p.getTransactionRef());
    }
}
