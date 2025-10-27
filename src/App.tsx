import { useState, useEffect } from 'react';
import { BrowserRouter as Router, Routes, Route, Navigate, useNavigate } from 'react-router-dom';
import { Sparkles, Package, Code, Layers, ArrowRight, Star, TrendingUp, BookOpen } from 'lucide-react';
import Header from './components/Header';
import Footer from './components/Footer';
import ProductCard from './components/ProductCard';
import ProductDetail from './components/ProductDetail';
import BlogCard from './components/BlogCard';
import BlogDetail from './components/BlogDetail';
import Cart from './components/Cart';
import CheckoutModal from './components/CheckoutModal';
import AdminLogin from './components/AdminLogin';
import AdminSignup from './components/AdminSignup';
import AdminLayout from './components/admin/AdminLayout';
import CategoryManager from './components/admin/CategoryManager';
import ProductManager from './components/admin/ProductManager';
import BlogManager from './components/admin/BlogManager';
import OrderManager from './components/admin/OrderManager';
import SettingsManager from './components/admin/SettingsManager';
import { CartProvider, useCart } from './contexts/CartContext';
import { supabase, type Product, type Category, type BlogPost } from './lib/supabase';

function AppContent() {
  const [products, setProducts] = useState<Product[]>([]);
  const [categories, setCategories] = useState<Category[]>([]);
  const [blogPosts, setBlogPosts] = useState<BlogPost[]>([]);
  const [loading, setLoading] = useState(true);
  const [selectedCategory, setSelectedCategory] = useState<string>('all');
  const [showCheckout, setShowCheckout] = useState(false);
  const [isAuthenticated, setIsAuthenticated] = useState(false);
  const { clearCart, cartItems } = useCart();
  const navigate = useNavigate();

  useEffect(() => {
    loadData();
    checkAuth();
  }, []);

  const checkAuth = async () => {
    const { data: { session } } = await supabase.auth.getSession();
    setIsAuthenticated(!!session);
  };

  const loadData = async () => {
    try {
      const [productsResult, categoriesResult, blogResult] = await Promise.all([
        supabase.from('products').select('*').eq('is_active', true).order('created_at', { ascending: false }),
        supabase.from('categories').select('*').order('name'),
        supabase.from('blog_posts').select('*').eq('is_published', true).order('published_at', { ascending: false }).limit(6),
      ]);

      if (productsResult.data) setProducts(productsResult.data);
      if (categoriesResult.data) setCategories(categoriesResult.data);
      if (blogResult.data) setBlogPosts(blogResult.data);
    } catch (error) {
      console.error('Error loading data:', error);
    } finally {
      setLoading(false);
    }
  };

  const handleViewProduct = (product: Product) => {
    navigate(`/product/${product.slug}`);
  };

  const handleViewBlog = (post: BlogPost) => {
    navigate(`/blog/${post.slug}`);
  };

  const handleCheckout = async (orderData: { name: string; email: string; phone: string }) => {
    if (cartItems.length === 0) return;

    try {
      const orders = cartItems.map(item => ({
        customer_name: orderData.name,
        customer_email: orderData.email,
        customer_phone: orderData.phone,
        product_id: item.product.id,
        total_amount: item.product.price * item.quantity,
        status: 'pending',
      }));

      const { error } = await supabase.from('orders').insert(orders);

      if (error) throw error;

      await clearCart();
      alert('Đặt hàng thành công! Chúng tôi sẽ liên hệ với bạn sớm nhất.');
      setShowCheckout(false);
    } catch (error) {
      console.error('Error creating orders:', error);
      alert('Có lỗi xảy ra. Vui lòng thử lại!');
    }
  };

  const filteredProducts = selectedCategory === 'all'
    ? products
    : products.filter(p => p.category_id === selectedCategory);

  const featuredProducts = products.filter(p => p.is_featured);

  const HomePage = () => (
    <div className="min-h-screen bg-gray-50">
      <Header />

      <section className="pt-24 pb-16 bg-gradient-to-br from-blue-600 via-blue-700 to-blue-900 text-white">
        <div className="container mx-auto px-4">
          <div className="max-w-4xl mx-auto text-center">
            <div className="inline-flex items-center space-x-2 bg-white/10 backdrop-blur-sm px-4 py-2 rounded-full mb-6">
              <Sparkles className="w-5 h-5" />
              <span className="text-sm font-medium">Giải pháp website chuyên nghiệp</span>
            </div>
            <h1 className="text-5xl md:text-6xl font-bold mb-6 leading-tight">
              Template Chất Lượng Cao
              <br />
              <span className="text-blue-200">Giá Cả Hợp Lý</span>
            </h1>
            <p className="text-xl md:text-2xl text-blue-100 mb-8 leading-relaxed">
              Cung cấp landing page, Zalo mini app, website bán hàng và quản lý
              <br />
              với thiết kế hiện đại, chuẩn SEO, phù hợp thị trường Việt Nam
            </p>
            <div className="flex justify-center">
              <a
                href="#products"
                className="bg-white text-blue-600 px-8 py-4 rounded-xl font-bold text-lg hover:bg-blue-50 transition-all shadow-lg hover:shadow-xl transform hover:-translate-y-1 flex items-center justify-center space-x-2"
              >
                <span>Khám phá sản phẩm</span>
                <ArrowRight className="w-5 h-5" />
              </a>
            </div>
          </div>
        </div>
      </section>

      <section className="py-16 bg-white">
        <div className="container mx-auto px-4">
          <div className="grid grid-cols-1 md:grid-cols-4 gap-8">
            <div className="text-center">
              <div className="bg-blue-100 w-16 h-16 rounded-full flex items-center justify-center mx-auto mb-4">
                <Package className="w-8 h-8 text-blue-600" />
              </div>
              <h3 className="font-bold text-lg mb-2">100+ Templates</h3>
              <p className="text-gray-600 text-sm">Đa dạng mẫu cho mọi ngành nghề</p>
            </div>
            <div className="text-center">
              <div className="bg-green-100 w-16 h-16 rounded-full flex items-center justify-center mx-auto mb-4">
                <Code className="w-8 h-8 text-green-600" />
              </div>
              <h3 className="font-bold text-lg mb-2">Code Chất Lượng</h3>
              <p className="text-gray-600 text-sm">Clean code, dễ tùy chỉnh</p>
            </div>
            <div className="text-center">
              <div className="bg-orange-100 w-16 h-16 rounded-full flex items-center justify-center mx-auto mb-4">
                <Layers className="w-8 h-8 text-orange-600" />
              </div>
              <h3 className="font-bold text-lg mb-2">Responsive 100%</h3>
              <p className="text-gray-600 text-sm">Tối ưu mọi thiết bị</p>
            </div>
            <div className="text-center">
              <div className="bg-red-100 w-16 h-16 rounded-full flex items-center justify-center mx-auto mb-4">
                <TrendingUp className="w-8 h-8 text-red-600" />
              </div>
              <h3 className="font-bold text-lg mb-2">Chuẩn SEO</h3>
              <p className="text-gray-600 text-sm">Tối ưu công cụ tìm kiếm</p>
            </div>
          </div>
        </div>
      </section>

      {featuredProducts.length > 0 && (
        <section className="py-16 bg-gray-50">
          <div className="container mx-auto px-4">
            <div className="text-center mb-12">
              <div className="inline-flex items-center space-x-2 bg-red-100 text-red-600 px-4 py-2 rounded-full mb-4">
                <Star className="w-5 h-5 fill-red-600" />
                <span className="font-bold">Sản phẩm nổi bật</span>
              </div>
              <h2 className="text-4xl font-bold text-gray-800">
                Được khách hàng yêu thích nhất
              </h2>
            </div>
            <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-8">
              {featuredProducts.map((product) => (
                <ProductCard
                  key={product.id}
                  product={product}
                  onViewDetails={handleViewProduct}
                />
              ))}
            </div>
          </div>
        </section>
      )}

      <section id="products" className="py-16 bg-white">
        <div className="container mx-auto px-4">
          <div className="text-center mb-12">
            <h2 className="text-4xl font-bold text-gray-800 mb-4">
              Khám phá sản phẩm của chúng tôi
            </h2>
            <p className="text-xl text-gray-600">
              Chọn giải pháp phù hợp với nhu cầu của bạn
            </p>
          </div>

          <div className="flex flex-wrap justify-center gap-4 mb-12">
            <button
              onClick={() => setSelectedCategory('all')}
              className={`px-6 py-3 rounded-lg font-medium transition-all ${
                selectedCategory === 'all'
                  ? 'bg-blue-600 text-white shadow-lg'
                  : 'bg-gray-200 text-gray-700 hover:bg-gray-300'
              }`}
            >
              Tất cả
            </button>
            {categories.map((category) => (
              <button
                key={category.id}
                onClick={() => setSelectedCategory(category.id)}
                className={`px-6 py-3 rounded-lg font-medium transition-all ${
                  selectedCategory === category.id
                    ? 'bg-blue-600 text-white shadow-lg'
                    : 'bg-gray-200 text-gray-700 hover:bg-gray-300'
                }`}
              >
                {category.name}
              </button>
            ))}
          </div>

          {loading ? (
            <div className="text-center py-12">
              <div className="animate-spin rounded-full h-12 w-12 border-b-2 border-blue-600 mx-auto"></div>
              <p className="mt-4 text-gray-600">Đang tải sản phẩm...</p>
            </div>
          ) : (
            <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-8">
              {filteredProducts.map((product) => (
                <ProductCard
                  key={product.id}
                  product={product}
                  onViewDetails={handleViewProduct}
                />
              ))}
            </div>
          )}
        </div>
      </section>

      <section id="blog" className="py-16 bg-white">
        <div className="container mx-auto px-4">
          <div className="text-center mb-12">
            <div className="inline-flex items-center space-x-2 bg-green-100 text-green-600 px-4 py-2 rounded-full mb-4">
              <BookOpen className="w-5 h-5" />
              <span className="font-bold">Blog & Kiến thức</span>
            </div>
            <h2 className="text-4xl font-bold text-gray-800 mb-4">
              Chia sẻ kiến thức và kinh nghiệm
            </h2>
            <p className="text-xl text-gray-600">
              Cập nhật những xu hướng mới nhất trong ngành công nghệ
            </p>
          </div>

          {loading ? (
            <div className="text-center py-12">
              <div className="animate-spin rounded-full h-12 w-12 border-b-2 border-blue-600 mx-auto"></div>
              <p className="mt-4 text-gray-600">Đang tải bài viết...</p>
            </div>
          ) : (
            <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-8">
              {blogPosts.map((post) => (
                <BlogCard
                  key={post.id}
                  post={post}
                  onReadMore={handleViewBlog}
                />
              ))}
            </div>
          )}
        </div>
      </section>

      <section id="contact" className="py-16 bg-gradient-to-br from-blue-600 to-blue-800 text-white">
        <div className="container mx-auto px-4 text-center">
          <h2 className="text-4xl font-bold mb-6">
            Bạn cần tư vấn hoặc có câu hỏi?
          </h2>
          <p className="text-xl text-blue-100 mb-8 max-w-2xl mx-auto">
            Đội ngũ chuyên gia của chúng tôi sẵn sàng hỗ trợ bạn 24/7
          </p>
          <button className="bg-white text-blue-600 px-8 py-4 rounded-xl font-bold text-lg hover:bg-blue-50 transition-all shadow-lg">
            Liên hệ ngay
          </button>
        </div>
      </section>

      <Footer />

      <Cart onCheckout={() => setShowCheckout(true)} />

      {showCheckout && (
        <CheckoutModal
          onClose={() => setShowCheckout(false)}
          onSubmit={handleCheckout}
        />
      )}
    </div>
  );

  const ProductDetailPage = () => {
    const product = products.find(p => window.location.pathname.includes(p.slug));
    if (!product) return <Navigate to="/" />;
    return (
      <>
        <Header />
        <ProductDetail product={product} onBack={() => navigate('/')} />
        <Footer />
        <Cart onCheckout={() => setShowCheckout(true)} />
        {showCheckout && (
          <CheckoutModal
            onClose={() => setShowCheckout(false)}
            onSubmit={handleCheckout}
          />
        )}
      </>
    );
  };

  const BlogDetailPage = () => {
    const post = blogPosts.find(p => window.location.pathname.includes(p.slug));
    if (!post) return <Navigate to="/" />;
    return (
      <>
        <Header />
        <BlogDetail post={post} onBack={() => navigate('/')} />
        <Footer />
        <Cart onCheckout={() => setShowCheckout(true)} />
        {showCheckout && (
          <CheckoutModal
            onClose={() => setShowCheckout(false)}
            onSubmit={handleCheckout}
          />
        )}
      </>
    );
  };

  const AdminPage = () => {
    const [adminPage, setAdminPage] = useState<'categories' | 'products' | 'orders' | 'blogs' | 'settings'>('categories');

    const renderAdminContent = () => {
      switch (adminPage) {
        case 'categories':
          return <CategoryManager />;
        case 'products':
          return <ProductManager />;
        case 'blogs':
          return <BlogManager />;
        case 'orders':
          return <OrderManager />;
        case 'settings':
          return <SettingsManager />;
        default:
          return <CategoryManager />;
      }
    };

    return (
      <AdminLayout
        currentPage={adminPage}
        onNavigate={(page) => setAdminPage(page as typeof adminPage)}
        onBackToSite={() => navigate('/')}
      >
        {renderAdminContent()}
      </AdminLayout>
    );
  };

  return (
    <Routes>
      <Route path="/" element={<HomePage />} />
      <Route path="/product/:slug" element={<ProductDetailPage />} />
      <Route path="/blog/:slug" element={<BlogDetailPage />} />
      <Route
        path="/admin/signup"
        element={<AdminSignup />}
      />
      <Route
        path="/admin/login"
        element={
          isAuthenticated ? (
            <Navigate to="/admin" />
          ) : (
            <AdminLogin onLoginSuccess={() => {
              setIsAuthenticated(true);
              navigate('/admin');
            }} />
          )
        }
      />
      <Route
        path="/admin"
        element={
          isAuthenticated ? <AdminPage /> : <Navigate to="/admin/login" />
        }
      />
    </Routes>
  );
}

function App() {
  return (
    <Router>
      <CartProvider>
        <AppContent />
      </CartProvider>
    </Router>
  );
}

export default App;
