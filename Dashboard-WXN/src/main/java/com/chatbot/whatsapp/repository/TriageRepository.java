package com.chatbot.whatsapp.repository;

import com.chatbot.whatsapp.entity.Triage;
import java.util.Optional;
import com.chatbot.whatsapp.entity.enums.TriageCategory;
import org.springframework.data.jpa.repository.JpaRepository;

public interface TriageRepository extends JpaRepository<Triage, Long> {

    long countByCategory(TriageCategory category);

    long countByRequiresHumanTrue();

    Optional<Triage> findByConversationId(Long conversationId);
}
