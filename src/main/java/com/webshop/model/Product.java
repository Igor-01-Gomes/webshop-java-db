package com.webshop.model;

public class Product {
    private final int id;
    private final String name;
    private final String brand;
    private final String color;
    private final int size;
    private final double price;
    private final int stockQty;

    public Product(int id, String name, String brand, String color, int size, double price, int stockQty) {
        this.id = id;
        this.name = name;
        this.brand = brand;
        this.color = color;
        this.size = size;
        this.price = price;
        this.stockQty = stockQty;
    }

    public int getId() {
        return id;
    }

    public String displayText() {
        return brand + " " + name + " | " + color + " | size " + size + " | " + price + " kr | stock " + stockQty;
    }
}
