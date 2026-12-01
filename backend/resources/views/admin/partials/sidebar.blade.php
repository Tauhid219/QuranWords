<aside class="main-sidebar sidebar-dark-primary elevation-4">
    <a href="{{ route('admin.dashboard') }}" class="brand-link">
        <img src="{{ asset('adminlte/dist/img/AdminLTELogo.png') }}" alt="Logo" class="brand-image img-circle elevation-3" style="opacity: .8">
        <span class="brand-text font-weight-light">{{ config('app.name') }}</span>
    </a>

    <div class="sidebar">
        <nav class="mt-2">
            <ul class="nav nav-pills nav-sidebar flex-column" data-widget="treeview" role="menu" data-accordion="false">
                <li class="nav-item">
                    <a href="{{ route('admin.dashboard') }}" class="nav-link {{ request()->routeIs('admin.dashboard') ? 'active' : '' }}">
                        <i class="nav-icon fas fa-tachometer-alt"></i>
                        <p>Dashboard</p>
                    </a>
                </li>
                <li class="nav-header">CONTENT</li>
                <li class="nav-item">
                    <a href="{{ route('admin.words.index') }}" class="nav-link {{ request()->routeIs('admin.words.*') ? 'active' : '' }}">
                        <i class="nav-icon fas fa-book-open"></i>
                        <p>Words</p>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="{{ route('admin.groups.index') }}" class="nav-link {{ request()->routeIs('admin.groups.*') ? 'active' : '' }}">
                        <i class="nav-icon fas fa-layer-group"></i>
                        <p>Groups</p>
                    </a>
                </li>
                <li class="nav-header">APP</li>
                <li class="nav-item">
                    <a href="{{ route('admin.publish.index') }}" class="nav-link {{ request()->routeIs('admin.publish.*') ? 'active' : '' }}">
                        <i class="nav-icon fas fa-cloud-upload-alt"></i>
                        <p>Publish</p>
                    </a>
                </li>
            </ul>
        </nav>
    </div>
</aside>
