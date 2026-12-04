package com.mediterranean.digital;

import jakarta.ws.rs.Consumes;
import jakarta.ws.rs.GET;
import jakarta.ws.rs.PUT;
import jakarta.ws.rs.Path;
import jakarta.ws.rs.PathParam;
import jakarta.ws.rs.Produces;
import jakarta.ws.rs.core.MediaType;

import java.util.List;

import io.quarkus.security.Authenticated;
import jakarta.annotation.security.RolesAllowed;

@Path("/")
@Produces(MediaType.APPLICATION_JSON)
@Authenticated
public class ProductResource {

    @GET
    @Path("products")
    public List<Product> list() {
        return List.of(
                new Product(1, "Olive Oil Extra Virgin", "Food", 12.50),
                new Product(2, "Dried Figs", "Food", 8.90),
                new Product(3, "Ceramic Amphora", "Home", 45.00),
                new Product(4, "Lavender Soap", "Personal Care", 6.30),
                new Product(5, "Sea Salt Flakes", "Food", 4.75)
        );
    }

    @RolesAllowed("catalog-manager")
    @PUT
    @Path("products/{id}")
    @Consumes(MediaType.APPLICATION_JSON)
    public Product updateProduct(@PathParam("id") int id, Product product) {
        return product;
    }

    @PUT
    @Path("products/{id}/price")
    @Consumes(MediaType.APPLICATION_JSON)
    public PriceUpdate updatePrice(@PathParam("id") int id, PriceUpdate priceUpdate) {
        return priceUpdate;
    }

    @GET
    @Path("orders")
    public List<Order> listOrders() {
        return List.of(
                new Order(1001, "Elena Papadopoulos", 3, "Delivered", "2026-11-20"),
                new Order(1002, "Lars Johansson", 1, "Shipped", "2026-11-22"),
                new Order(1003, "Chiara Moretti", 5, "Pending", "2026-11-24"),
                new Order(1004, "Willem De Vries", 2, "Pending", "2026-11-24")
        );
    }

    @PUT
    @Path("orders/{id}/status")
    @Consumes(MediaType.APPLICATION_JSON)
    public StatusUpdate updateOrderStatus(@PathParam("id") int id, StatusUpdate statusUpdate) {
        return statusUpdate;
    }

    @GET
    @Path("admin/stats")
    public Stats stats() {
        return new Stats(142, 23, 5, 4);
    }
}
