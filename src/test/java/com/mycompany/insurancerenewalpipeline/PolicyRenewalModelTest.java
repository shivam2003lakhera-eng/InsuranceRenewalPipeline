package com.mycompany.insurancerenewalpipeline;

import org.junit.jupiter.api.Test;
import static org.junit.jupiter.api.Assertions.*;

public class PolicyRenewalModelTest {

    @Test
    public void testPolicyParentIdAndRenewalState() {
        Policy originalPolicy = new Policy();
        originalPolicy.setPolicyId(1);
        originalPolicy.setPolicyNumber("POL-LIFE-2022-001");
        originalPolicy.setPolicyStatus("ACTIVE");
        assertNull(originalPolicy.getParentPolicyId());
        assertFalse(originalPolicy.isRenewed());

        // Mark as renewed
        originalPolicy.setPolicyStatus("RENEWED");
        assertTrue(originalPolicy.isRenewed());

        // Create renewed policy
        Policy renewedPolicy = new Policy();
        renewedPolicy.setPolicyId(2);
        renewedPolicy.setPolicyNumber("POL-LIFE-2022-001-R1");
        renewedPolicy.setParentPolicyId(1);
        renewedPolicy.setPolicyStatus("ACTIVE");

        assertEquals(Integer.valueOf(1), renewedPolicy.getParentPolicyId(), "Renewed policy must reference parent policy ID");
        assertFalse(renewedPolicy.isRenewed());
        assertEquals("ACTIVE", renewedPolicy.getPolicyStatus());
    }

    @Test
    public void testPolicyPremiumAmount() {
        Policy policy = new Policy();
        policy.setPremiumAmount(15000.50);
        assertEquals(15000.50, policy.getPremiumAmount(), 0.001);
    }
}
