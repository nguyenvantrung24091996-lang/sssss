import { ArrowLeft, Check, ExternalLink, ShoppingCart, Eye, TrendingUp, Star } from 'lucide-react';
import { useState } from 'react';
import type { Product } from '../lib/supabase';
import { useCart } from '../contexts/CartContext';

interface ProductDetailProps {
  product: Product;
  onBack: () => void;
}

export default function ProductDetail({ product, onBack }: ProductDetailProps) {
  const [showOrderForm, setShowOrderForm] = useState(false);
  const [formData, setFormData] = useState({
    name: '',
    email: '',
    phone: '',
  });
  const { addToCart, setIsOpen } = useCart();

  const discountPercent = product.original_price
    ? Math.round(((product.original_price - product.price) / product.original_price) * 100)
    : 0;

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    alert('Đặt hàng thành công! Chúng tôi sẽ liên hệ với bạn sớm nhất.');
    setShowOrderForm(false);
    setFormData({ name: '', email: '', phone: '' });
  };

  const handleAddToCart = async () => {
    try {
      await addToCart(product);
      setIsOpen(true);
    } catch (error) {
      alert('Có lỗi xảy ra khi thêm vào giỏ hàng');
    }
  };

  return (
    <div className="min-h-screen bg-gray-50 pt-20">
      <div className="container mx-auto px-4 py-8">
        <button
          onClick={onBack}
          className="flex items-center space-x-2 text-gray-600 hover:text-blue-600 font-medium mb-6 transition-colors"
        >
          <ArrowLeft className="w-5 h-5" />
          <span>Quay lại</span>
        </button>

        <div className="bg-white rounded-2xl shadow-lg overflow-hidden">
          <div className="grid grid-cols-1 lg:grid-cols-2 gap-8 p-8">
            <div>
              <div className="relative">
                <img
                  src={product.image_url}
                  alt={product.name}
                  className="w-full rounded-xl shadow-lg"
                />
                {product.is_featured && (
                  <div className="absolute top-4 left-4 bg-red-500 text-white px-4 py-2 rounded-full text-sm font-bold flex items-center space-x-1 shadow-lg">
                    <Star className="w-4 h-4 fill-white" />
                    <span>Nổi bật</span>
                  </div>
                )}
                {discountPercent > 0 && (
                  <div className="absolute top-4 right-4 bg-orange-500 text-white px-4 py-2 rounded-full text-sm font-bold shadow-lg">
                    -{discountPercent}%
                  </div>
                )}
              </div>

              {product.demo_url && (
                <a
                  href={product.demo_url}
                  target="_blank"
                  rel="noopener noreferrer"
                  className="mt-6 flex items-center justify-center space-x-2 text-blue-600 hover:text-blue-700 font-medium bg-blue-50 py-3 rounded-lg hover:bg-blue-100 transition-colors"
                >
                  <ExternalLink className="w-5 h-5" />
                  <span>Xem Demo Trực Tiếp</span>
                </a>
              )}

              <div className="mt-6 grid grid-cols-2 gap-4">
                <div className="bg-gray-50 rounded-lg p-4 text-center">
                  <div className="flex items-center justify-center space-x-2 text-gray-600 mb-1">
                    <Eye className="w-5 h-5" />
                    <span className="text-sm font-medium">Lượt xem</span>
                  </div>
                  <div className="text-2xl font-bold text-gray-800">
                    {product.view_count.toLocaleString('vi-VN')}
                  </div>
                </div>
                <div className="bg-gray-50 rounded-lg p-4 text-center">
                  <div className="flex items-center justify-center space-x-2 text-green-600 mb-1">
                    <TrendingUp className="w-5 h-5" />
                    <span className="text-sm font-medium">Đã bán</span>
                  </div>
                  <div className="text-2xl font-bold text-gray-800">
                    {product.sold_count}
                  </div>
                </div>
              </div>
            </div>

            <div className="flex flex-col">
              <h1 className="text-4xl font-bold text-gray-800 mb-4">{product.name}</h1>

              <div className="flex items-end space-x-4 mb-6">
                <div className="text-5xl font-bold text-blue-600">
                  {product.price.toLocaleString('vi-VN')}đ
                </div>
                {product.original_price && (
                  <div className="text-2xl text-gray-400 line-through pb-2">
                    {product.original_price.toLocaleString('vi-VN')}đ
                  </div>
                )}
              </div>

              <div className="bg-blue-50 border-l-4 border-blue-600 rounded-lg p-6 mb-6">
                <p className="text-gray-700 leading-relaxed text-lg">{product.full_description}</p>
              </div>

              <div className="mb-8">
                <h3 className="font-bold text-2xl text-gray-800 mb-4">Tính năng nổi bật:</h3>
                <ul className="space-y-3">
                  {product.features.map((feature, index) => (
                    <li key={index} className="flex items-start space-x-3">
                      <div className="bg-green-100 rounded-full p-1 mt-0.5">
                        <Check className="w-5 h-5 text-green-600" />
                      </div>
                      <span className="text-gray-700 text-lg">{feature}</span>
                    </li>
                  ))}
                </ul>
              </div>

              <div className="mt-auto">
                {!showOrderForm ? (
                  <div className="space-y-3">
                    <button
                      onClick={() => setShowOrderForm(true)}
                      className="w-full bg-green-600 text-white py-4 rounded-xl font-bold text-lg hover:bg-green-700 transition-colors flex items-center justify-center space-x-2 shadow-lg"
                    >
                      <ShoppingCart className="w-6 h-6" />
                      <span>Đặt mua ngay</span>
                    </button>
                    <button
                      onClick={handleAddToCart}
                      className="w-full bg-blue-600 text-white py-4 rounded-xl font-bold text-lg hover:bg-blue-700 transition-colors flex items-center justify-center space-x-2"
                    >
                      <ShoppingCart className="w-6 h-6" />
                      <span>Thêm vào giỏ hàng</span>
                    </button>
                  </div>
                ) : (
                  <form onSubmit={handleSubmit} className="space-y-4 bg-gray-50 p-6 rounded-xl">
                    <h4 className="font-bold text-xl text-gray-800 mb-4">Thông tin đặt hàng</h4>
                    <div>
                      <label className="block text-sm font-medium text-gray-700 mb-2">
                        Họ và tên *
                      </label>
                      <input
                        type="text"
                        required
                        value={formData.name}
                        onChange={(e) => setFormData({ ...formData, name: e.target.value })}
                        className="w-full px-4 py-3 border border-gray-300 rounded-lg focus:ring-2 focus:ring-blue-500 focus:border-transparent"
                        placeholder="Nguyễn Văn A"
                      />
                    </div>
                    <div>
                      <label className="block text-sm font-medium text-gray-700 mb-2">
                        Email *
                      </label>
                      <input
                        type="email"
                        required
                        value={formData.email}
                        onChange={(e) => setFormData({ ...formData, email: e.target.value })}
                        className="w-full px-4 py-3 border border-gray-300 rounded-lg focus:ring-2 focus:ring-blue-500 focus:border-transparent"
                        placeholder="email@example.com"
                      />
                    </div>
                    <div>
                      <label className="block text-sm font-medium text-gray-700 mb-2">
                        Số điện thoại *
                      </label>
                      <input
                        type="tel"
                        required
                        value={formData.phone}
                        onChange={(e) => setFormData({ ...formData, phone: e.target.value })}
                        className="w-full px-4 py-3 border border-gray-300 rounded-lg focus:ring-2 focus:ring-blue-500 focus:border-transparent"
                        placeholder="0901234567"
                      />
                    </div>
                    <div className="flex space-x-3 pt-2">
                      <button
                        type="button"
                        onClick={() => setShowOrderForm(false)}
                        className="flex-1 bg-gray-200 text-gray-700 py-3 rounded-lg font-medium hover:bg-gray-300 transition-colors"
                      >
                        Hủy
                      </button>
                      <button
                        type="submit"
                        className="flex-1 bg-green-600 text-white py-3 rounded-lg font-medium hover:bg-green-700 transition-colors"
                      >
                        Xác nhận đặt hàng
                      </button>
                    </div>
                  </form>
                )}
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}
