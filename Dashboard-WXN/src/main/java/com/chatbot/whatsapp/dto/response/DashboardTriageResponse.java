package com.chatbot.whatsapp.dto.response;

import com.chatbot.whatsapp.entity.Conversation;
import com.chatbot.whatsapp.entity.Customer;
import com.chatbot.whatsapp.entity.Triage;
import com.chatbot.whatsapp.entity.enums.ConversationStatus;
import com.chatbot.whatsapp.entity.enums.TriageCategory;
import com.chatbot.whatsapp.entity.enums.TriagePriority;
import com.chatbot.whatsapp.util.PhoneNumbers;
import io.swagger.v3.oas.annotations.media.Schema;
import java.time.Instant;

@Schema(description = "Triagem pronta para exibição no dashboard")
public record DashboardTriageResponse(
        Long triageId,
        Long conversationId,
        String customerName,
        String customerPhone,
        String companyName,
        TriageCategory category,
        TriagePriority priority,
        String subject,
        String customerNeed,
        String summary,
        boolean requiresHuman,
        ConversationStatus conversationStatus,
        String assignedTo,
        Instant lastInteractionAt,
        Instant updatedAt,
        @Schema(description = "Link https://wa.me/<telefone> para continuar a conversa com o cliente no "
                + "WhatsApp; nulo quando o telefone estiver ausente ou for inválido",
                example = "https://wa.me/5511999999999")
        String customerWhatsAppUrl
) {
    public DashboardTriageResponse(Conversation conversation, Customer customer, Triage triage) {
        this(
                triage == null ? null : triage.getId(),
                conversation.getId(),
                customer.getName(),
                customer.getPhoneNumber(),
                customer.getCompanyName(),
                triage == null ? null : triage.getCategory(),
                triage == null ? null : triage.getPriority(),
                triage == null ? null : triage.getSubject(),
                triage == null ? null : triage.getCustomerNeed(),
                triage == null ? null : triage.getSummary(),
                triage == null ? conversation.getStatus() == ConversationStatus.WAITING_HUMAN || conversation.getStatus() == ConversationStatus.HUMAN_ACTIVE : triage.isRequiresHuman(),
                conversation.getStatus(),
                conversation.getAssignedTo(),
                conversation.getLastInteractionAt(),
                triage == null ? conversation.getLastInteractionAt() : triage.getUpdatedAt(),
                PhoneNumbers.whatsAppLink(customer.getPhoneNumber()).orElse(null)
        );
    }
}
