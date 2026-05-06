package com.nttdata.clientservice.model;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;
import org.springframework.data.annotation.Id;
import org.springframework.data.mongodb.core.mapping.Document;

/**
 * Entity representing a bank client.
 */
@Document(collection = "clients")
@Data
@NoArgsConstructor
@AllArgsConstructor
public class Client {

    @Id
    private String id;

    private String documentType; // e.g., DNI, CEX, PASSPORT

    private String documentNumber;

    private String clientType; // PERSONAL, EMPRESARIAL

    private String profile; // VIP, PYME, etc.

    private String name;

    private String email;

    private String phone;
}
