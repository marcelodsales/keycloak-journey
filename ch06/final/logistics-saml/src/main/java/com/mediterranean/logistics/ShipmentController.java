package com.mediterranean.logistics;

import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.saml2.provider.service.authentication.Saml2AuthenticatedPrincipal;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;

import java.util.List;

@Controller
public class ShipmentController {

    @GetMapping("/")
    public String home(@AuthenticationPrincipal Saml2AuthenticatedPrincipal principal, Model model) {
        addUserAttributes(principal, model);
        model.addAttribute("shipments", List.of(
                new Shipment("SHP-2024-001", "Warehouse A", "Distribution Center B", "In Transit"),
                new Shipment("SHP-2024-002", "Distribution Center B", "Warehouse C", "Delivered"),
                new Shipment("SHP-2024-003", "Warehouse C", "Warehouse A", "Customs Hold")
        ));
        return "home";
    }

    @GetMapping("/routes")
    public String routes(@AuthenticationPrincipal Saml2AuthenticatedPrincipal principal, Model model) {
        addUserAttributes(principal, model);
        model.addAttribute("routes", List.of(
                new Route("Mediterranean Central", "1,240 km", "3.2 days", "€ 14.50"),
                new Route("Atlantic Corridor", "2,180 km", "5.1 days", "€ 22.80"),
                new Route("Continental Express", "890 km", "1.8 days", "€ 18.30")
        ));
        return "routes";
    }

    @GetMapping("/partners")
    public String partners(@AuthenticationPrincipal Saml2AuthenticatedPrincipal principal, Model model) {
        addUserAttributes(principal, model);
        model.addAttribute("partners", List.of(
                new Partner("TransMed Shipping", "Carrier", "Southern Europe", "Active"),
                new Partner("Nordic Freight AG", "Carrier", "Northern Europe", "Active"),
                new Partner("Aegean Warehousing", "Storage", "Eastern Mediterranean", "Active")
        ));
        return "partners";
    }

    private void addUserAttributes(Saml2AuthenticatedPrincipal principal, Model model) {
        model.addAttribute("name", principal.getFirstAttribute("firstName"));
        model.addAttribute("email", principal.getName());
    }

    record Shipment(String id, String origin, String destination, String status) {}
    record Route(String name, String distance, String transitTime, String costPerUnit) {}
    record Partner(String name, String type, String region, String status) {}
}
