node 'webserver' {
  package { 'apache2':
    ensure => installed,
  }

  file { '/var/www/html/index.html':
    ensure  => file,
    content => '<html><body><h1>AWS DevOps Automation and Monitoring System</h1><p>Apache managed by Puppet.</p></body></html>',
    require => Package['apache2'],
  }

  service { 'apache2':
    ensure  => running,
    enable  => true,
    require => Package['apache2'],
  }
}
