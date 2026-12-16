using System;

[Serializable()]
public class CartLineItem
{
    public int ProductId { get; set; }
    public string ProductName { get; set; }
    public decimal Price { get; set; }
    public string ImageFileName { get; set; }
    public int Quantity { get; set; }

    public decimal LineTotal
    {
        get { return Price * Quantity; }
    }
}