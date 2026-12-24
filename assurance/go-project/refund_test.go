package shop

import (
	"testing"

	ixtrace "github.com/agent-ix/ix-trace-go"
)

func TestRefundUpToAmountPaidIsAccepted(t *testing.T) {
	ixtrace.Verifies(t, "FR-001-AC-1")
	if !Refund(Order{Paid: 500}, 500) {
		t.Error("a refund of the amount paid was refused")
	}
}

func TestRefundAboveAmountPaidIsRefused(t *testing.T) {
	ixtrace.Verifies(t, "FR-001-AC-2")
	if Refund(Order{Paid: 500}, 501) {
		t.Error("a refund above the amount paid was accepted")
	}
}
