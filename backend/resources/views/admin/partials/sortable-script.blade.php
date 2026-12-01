{{--
    Drag-to-reorder for any <tbody data-sortable-url="..."> whose <tr> rows carry data-id.
    Saves the new order immediately via AJAX.
--}}
<script src="{{ asset('adminlte/plugins/jquery-ui/jquery-ui.min.js') }}"></script>
<script>
    $(function () {
        $('[data-sortable-url]').each(function () {
            const $list = $(this);

            $list.sortable({
                handle: '.sortable-handle',
                placeholder: 'sortable-placeholder',
                axis: 'y',
                helper: function (e, tr) {
                    // keep cell widths while dragging a table row
                    const $orig = tr.children();
                    const $helper = tr.clone();
                    $helper.children().each(function (i) { $(this).width($orig.eq(i).width()); });
                    return $helper;
                },
                update: function () {
                    const ids = $list.children('[data-id]').map(function () { return $(this).data('id'); }).get();

                    $list.find('.row-number').each(function (i) { $(this).text(i + 1); });

                    $.ajax({
                        url: $list.data('sortable-url'),
                        method: 'POST',
                        data: { ids: ids, _token: $('meta[name="csrf-token"]').attr('content') },
                    }).done(function () {
                        $('#sort-status').removeClass('text-danger').addClass('text-success').text('Order saved').show().delay(1500).fadeOut();
                    }).fail(function () {
                        $('#sort-status').removeClass('text-success').addClass('text-danger').text('Could not save order — reload the page').show();
                    });
                },
            });
        });
    });
</script>
