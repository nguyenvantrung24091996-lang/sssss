import { Eye, ShoppingBag, Star, TrendingUp, ShoppingCart } from 'lucide-react';
import type { Product } from '../lib/supabase';
import { useCart } from '../contexts/CartContext';

interface ProductCardProps {
  product: Product;
  onViewDetails: (product: Product) => void;
}

export default function ProductCard({ product, onViewDetails }: ProductCardProps) {
  const { addToCart, setIsOpen } = useCart();
  const discountPercent = product.original_price
    ? Math.round(((product.original_price - product.price) / product.original_price) * 100)
    : 0;

  const handleAddToCart = async (e: React.MouseEvent) => {
    e.stopPropagation();
    try {
      await addToCart(product);
      setIsOpen(true);
    } catch (error) {
      alert('Có lỗi xảy ra khi thêm vào giỏ hàng');
    }
  };

  return (
    <div className="bg-white rounded-xl shadow-lg overflow-hidden hover:shadow-2xl transition-all duration-300 transform hover:-translate-y-2 group">
      <div className="relative overflow-hidden">
        <img
          src={product.image_url}
          alt={product.name}
          className="w-full h-56 object-cover group-hover:scale-110 transition-transform duration-500"
        />
        {product.is_featured && (
          <div className="absolute top-4 left-4 bg-red-500 text-white px-3 py-1 rounded-full text-sm font-bold flex items-center space-x-1">
            <Star className="w-4 h-4 fill-white" />
            <span>Nổi bật</span>
          </div>
        )}
        {discountPercent > 0 && (
          <div className="absolute top-4 right-4 bg-orange-500 text-white px-3 py-1 rounded-full text-sm font-bold">
            -{discountPercent}%
          </div>
        )}
        <div className="absolute bottom-4 left-4 right-4 opacity-0 group-hover:opacity-100 transition-opacity duration-300">
          <button
            onClick={() => onViewDetails(product)}
            className="w-full bg-blue-600 text-white py-2 rounded-lg font-medium hover:bg-blue-700 transition-colors flex items-center justify-center space-x-2"
          >
            <Eye className="w-4 h-4" />
            <span>Xem chi tiết</span>
          </button>
        </div>
      </div>

      <div className="p-5">
        <h3 className="text-lg font-bold text-gray-800 mb-2 line-clamp-2 h-14">
          {product.name}
        </h3>

        <p className="text-gray-600 text-sm mb-4 line-clamp-2 h-10">
          {product.description}
        </p>

        <div className="flex items-center justify-between mb-4 text-sm text-gray-500">
          <div className="flex items-center space-x-1">
            <Eye className="w-4 h-4" />
            <span>{product.view_count.toLocaleString('vi-VN')} lượt xem</span>
          </div>
          <div className="flex items-center space-x-1 text-green-600">
            <TrendingUp className="w-4 h-4" />
            <span>{product.sold_count} đã bán</span>
          </div>
        </div>

        <div className="flex items-end justify-between">
          <div>
            <div className="text-2xl font-bold text-blue-600">
              {product.price.toLocaleString('vi-VN')}đ
            </div>
            {product.original_price && (
              <div className="text-sm text-gray-400 line-through">
                {product.original_price.toLocaleString('vi-VN')}đ
              </div>
            )}
          </div>
          <div className="flex space-x-2">
            <button
              onClick={handleAddToCart}
              className="bg-green-600 text-white p-2 rounded-lg hover:bg-green-700 transition-colors"
              title="Thêm vào giỏ hàng"
            >
              <ShoppingCart className="w-5 h-5" />
            </button>
            <button
              onClick={() => onViewDetails(product)}
              className="bg-blue-600 text-white p-2 rounded-lg hover:bg-blue-700 transition-colors"
              title="Xem chi tiết"
            >
              <Eye className="w-5 h-5" />
            </button>
          </div>
        </div>
      </div>
    </div>
  );
}
